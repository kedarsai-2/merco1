import { Injectable, Logger, OnModuleDestroy, OnModuleInit } from '@nestjs/common';
import { randomUUID } from 'crypto';
import { Kafka, Consumer, Producer } from 'kafkajs';
import { AnalyticsRepository } from '../analytics/analytics.repository';

type EventEnvelope = {
  eventId?: string;
  eventName?: string;
  occurredAt?: string;
  payload?: Record<string, unknown>;
};

@Injectable()
export class KafkaEventConsumer implements OnModuleInit, OnModuleDestroy {
  private readonly logger = new Logger(KafkaEventConsumer.name);
  private consumer: Consumer | null = null;
  private producer: Producer | null = null;
  private readonly enabled =
    process.env.KAFKA_ENABLED === 'true' && process.env.KAFKA_CONSUMER_ENABLED !== 'false';
  private readonly topicPrefix = process.env.KAFKA_TOPIC_PREFIX ?? 'way2news';
  private readonly retries = Number(process.env.KAFKA_CONSUMER_RETRIES ?? '3');
  private readonly retryBackoffMs = Number(process.env.KAFKA_CONSUMER_RETRY_BACKOFF_MS ?? '250');
  private readonly dlqSuffix = process.env.KAFKA_DLQ_SUFFIX ?? '.dlq';
  private readonly requestTimeoutMs = Number(process.env.KAFKA_REQUEST_TIMEOUT_MS ?? '30000');
  private readonly connectionTimeoutMs = Number(process.env.KAFKA_CONNECTION_TIMEOUT_MS ?? '3000');
  private readonly authTimeoutMs = Number(process.env.KAFKA_AUTH_TIMEOUT_MS ?? '10000');
  private readonly consumerSessionTimeoutMs = Number(process.env.KAFKA_CONSUMER_SESSION_TIMEOUT_MS ?? '30000');
  private readonly consumerHeartbeatIntervalMs = Number(process.env.KAFKA_CONSUMER_HEARTBEAT_INTERVAL_MS ?? '3000');
  private readonly sslEnabled = process.env.KAFKA_SSL_ENABLED === 'true';
  private readonly sslRejectUnauthorized = process.env.KAFKA_SSL_REJECT_UNAUTHORIZED !== 'false';
  private readonly saslMechanism = (process.env.KAFKA_SASL_MECHANISM ?? 'plain') as
    | 'plain'
    | 'scram-sha-256'
    | 'scram-sha-512';
  private readonly saslUsername = process.env.KAFKA_SASL_USERNAME;
  private readonly saslPassword = process.env.KAFKA_SASL_PASSWORD;

  constructor(private readonly analyticsRepository: AnalyticsRepository) {}

  async onModuleInit(): Promise<void> {
    if (!this.enabled) {
      this.logger.warn('Kafka consumer disabled');
      return;
    }

    const brokers = (process.env.KAFKA_BROKERS ?? '')
      .split(',')
      .map((broker) => broker.trim())
      .filter(Boolean);
    if (brokers.length === 0) {
      throw new Error('KAFKA_ENABLED=true but KAFKA_BROKERS is empty');
    }
    if (this.saslUsername && !this.saslPassword) {
      throw new Error('KAFKA_SASL_USERNAME is set but KAFKA_SASL_PASSWORD is missing');
    }

    const kafka = new Kafka({
      clientId: process.env.KAFKA_CLIENT_ID ?? 'analytics-service',
      brokers,
      ssl: this.sslEnabled ? { rejectUnauthorized: this.sslRejectUnauthorized } : undefined,
      sasl: this.buildSaslConfig(),
      connectionTimeout: this.connectionTimeoutMs,
      authenticationTimeout: this.authTimeoutMs,
      requestTimeout: this.requestTimeoutMs,
      retry: {
        retries: this.retries,
        initialRetryTime: this.retryBackoffMs,
        maxRetryTime: this.retryBackoffMs * 20
      }
    });

    this.consumer = kafka.consumer({
      groupId: process.env.KAFKA_ANALYTICS_GROUP_ID ?? 'analytics-consumer-group',
      sessionTimeout: this.consumerSessionTimeoutMs,
      heartbeatInterval: this.consumerHeartbeatIntervalMs,
      retry: {
        retries: this.retries,
        initialRetryTime: this.retryBackoffMs,
        maxRetryTime: this.retryBackoffMs * 20
      }
    });
    this.producer = kafka.producer({
      idempotent: true,
      maxInFlightRequests: 1,
      retry: {
        retries: this.retries,
        initialRetryTime: this.retryBackoffMs,
        maxRetryTime: this.retryBackoffMs * 20
      }
    });

    await this.producer.connect();
    await this.consumer.connect();

    const topics = [
      `${this.topicPrefix}.user.read_article`,
      `${this.topicPrefix}.notification.sent`,
      `${this.topicPrefix}.notification.article_published_processed`
    ];
    for (const topic of topics) {
      await this.consumer.subscribe({ topic, fromBeginning: false });
    }

    await this.consumer.run({
      eachMessage: async ({ topic, partition, message }) => {
        await this.handleMessage(topic, partition, message.offset, message.value?.toString() ?? '');
      }
    });

    this.logger.log(`Kafka consumer started for topics: ${topics.join(', ')}`);
  }

  async onModuleDestroy(): Promise<void> {
    if (this.consumer) {
      await this.consumer.disconnect();
      this.consumer = null;
    }
    if (this.producer) {
      await this.producer.disconnect();
      this.producer = null;
    }
  }

  private async handleMessage(
    topic: string,
    partition: number,
    offset: string,
    rawValue: string
  ): Promise<void> {
    let envelope: EventEnvelope;
    try {
      envelope = rawValue ? (JSON.parse(rawValue) as EventEnvelope) : {};
    } catch (error) {
      await this.publishDlq(topic, {
        eventId: randomUUID(),
        rawValue,
        error: `Invalid JSON payload: ${(error as Error).message}`,
        offset,
        partition
      });
      return;
    }

    const eventName = envelope.eventName ?? topic.replace(`${this.topicPrefix}.`, '');
    const eventId = envelope.eventId ?? `${topic}:${partition}:${offset}`;
    const alreadyProcessed = await this.analyticsRepository.isEventConsumed(eventId);
    if (alreadyProcessed) {
      return;
    }

    for (let attempt = 1; attempt <= this.retries + 1; attempt++) {
      try {
        await this.processEnvelope(eventName, envelope);
        await this.analyticsRepository.markEventConsumed({
          eventId,
          topic,
          partition,
          offset
        });
        return;
      } catch (error) {
        if (attempt > this.retries) {
          await this.publishDlq(topic, {
            eventId,
            envelope,
            error: (error as Error).message,
            offset,
            partition
          });
          return;
        }
        await this.sleep(this.retryBackoffMs * attempt);
      }
    }
  }

  private async processEnvelope(eventName: string, envelope: EventEnvelope): Promise<void> {
    const payload = envelope.payload ?? {};
    const occurredAt = envelope.occurredAt ?? new Date().toISOString();

    if (eventName === 'user.read_article') {
      await this.analyticsRepository.insertEvent({
        eventType: 'user.read_article',
        userId: this.asString(payload.userId),
        articleId: this.asString(payload.articleId),
        payload,
        occurredAt
      });
      const articleId = this.asString(payload.articleId);
      if (articleId) {
        await this.analyticsRepository.incrementArticleViews(articleId);
      }
      return;
    }

    if (eventName === 'notification.sent') {
      await this.analyticsRepository.insertEvent({
        eventType: 'notification.sent',
        userId: this.asString(payload.userId),
        payload,
        occurredAt
      });
      return;
    }

    if (eventName === 'notification.article_published_processed') {
      await this.analyticsRepository.insertEvent({
        eventType: 'notification.article_published_processed',
        articleId: this.asString(payload.articleId),
        payload,
        occurredAt
      });
      return;
    }

    throw new Error(`Unsupported event name: ${eventName}`);
  }

  private asString(value: unknown): string | undefined {
    return typeof value === 'string' ? value : undefined;
  }

  private buildSaslConfig():
    | { mechanism: 'plain'; username: string; password: string }
    | { mechanism: 'scram-sha-256'; username: string; password: string }
    | { mechanism: 'scram-sha-512'; username: string; password: string }
    | undefined {
    if (!(this.saslUsername && this.saslPassword)) {
      return undefined;
    }

    switch (this.saslMechanism) {
      case 'scram-sha-256':
        return { mechanism: 'scram-sha-256', username: this.saslUsername, password: this.saslPassword };
      case 'scram-sha-512':
        return { mechanism: 'scram-sha-512', username: this.saslUsername, password: this.saslPassword };
      default:
        return { mechanism: 'plain', username: this.saslUsername, password: this.saslPassword };
    }
  }

  private async publishDlq(topic: string, payload: Record<string, unknown>): Promise<void> {
    if (!this.producer) {
      return;
    }
    const dlqTopic = `${topic}${this.dlqSuffix}`;
    await this.producer.send({
      topic: dlqTopic,
      messages: [
        {
          key: randomUUID(),
          value: JSON.stringify({
            ...payload,
            failedAt: new Date().toISOString()
          })
        }
      ]
    });
    this.logger.error(`Message moved to DLQ topic: ${dlqTopic}`);
  }

  private async sleep(ms: number): Promise<void> {
    await new Promise((resolve) => setTimeout(resolve, ms));
  }
}
