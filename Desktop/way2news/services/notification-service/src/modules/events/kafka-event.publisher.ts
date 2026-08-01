import { Injectable, Logger, OnModuleDestroy, OnModuleInit } from '@nestjs/common';
import { randomUUID } from 'crypto';
import { Kafka, Producer } from 'kafkajs';
import { DomainEvent, EventPublisher } from './event-publisher.interface';

@Injectable()
export class KafkaEventPublisher implements EventPublisher, OnModuleInit, OnModuleDestroy {
  private readonly logger = new Logger(KafkaEventPublisher.name);
  private producer: Producer | null = null;
  private readonly enabled = process.env.KAFKA_ENABLED === 'true';
  private readonly topicPrefix = process.env.KAFKA_TOPIC_PREFIX ?? 'way2news';
  private readonly retries = Number(process.env.KAFKA_PRODUCER_RETRIES ?? '3');
  private readonly retryBackoffMs = Number(process.env.KAFKA_PRODUCER_RETRY_BACKOFF_MS ?? '250');
  private readonly dlqSuffix = process.env.KAFKA_DLQ_SUFFIX ?? '.dlq';
  private readonly requestTimeoutMs = Number(process.env.KAFKA_REQUEST_TIMEOUT_MS ?? '30000');
  private readonly connectionTimeoutMs = Number(process.env.KAFKA_CONNECTION_TIMEOUT_MS ?? '3000');
  private readonly authTimeoutMs = Number(process.env.KAFKA_AUTH_TIMEOUT_MS ?? '10000');
  private readonly transactionTimeoutMs = Number(process.env.KAFKA_PRODUCER_TRANSACTION_TIMEOUT_MS ?? '60000');
  private readonly sslEnabled = process.env.KAFKA_SSL_ENABLED === 'true';
  private readonly sslRejectUnauthorized = process.env.KAFKA_SSL_REJECT_UNAUTHORIZED !== 'false';
  private readonly saslMechanism = (process.env.KAFKA_SASL_MECHANISM ?? 'plain') as
    | 'plain'
    | 'scram-sha-256'
    | 'scram-sha-512';
  private readonly saslUsername = process.env.KAFKA_SASL_USERNAME;
  private readonly saslPassword = process.env.KAFKA_SASL_PASSWORD;

  async onModuleInit(): Promise<void> {
    if (!this.enabled) {
      this.logger.warn('Kafka publishing disabled (KAFKA_ENABLED=false)');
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
      clientId: process.env.KAFKA_CLIENT_ID ?? 'notification-service',
      brokers,
      ssl: this.sslEnabled ? { rejectUnauthorized: this.sslRejectUnauthorized } : undefined,
      sasl: this.buildSaslConfig(),
      connectionTimeout: this.connectionTimeoutMs,
      authenticationTimeout: this.authTimeoutMs,
      requestTimeout: this.requestTimeoutMs
    });

    this.producer = kafka.producer({
      idempotent: true,
      maxInFlightRequests: 1,
      transactionTimeout: this.transactionTimeoutMs,
      retry: {
        retries: this.retries,
        initialRetryTime: this.retryBackoffMs,
        maxRetryTime: this.retryBackoffMs * 20
      }
    });

    await this.producer.connect();
    this.logger.log(`Kafka producer connected to ${brokers.join(',')}`);
  }

  async publish<TPayload>(event: DomainEvent<TPayload>): Promise<void> {
    if (!this.enabled || !this.producer) {
      this.logger.log(`Event skipped (Kafka disabled): ${event.name}`);
      return;
    }

    const topic = this.resolveTopic(event.name);
    const eventId = randomUUID();

    for (let attempt = 1; attempt <= this.retries + 1; attempt++) {
      try {
        await this.producer.send({
          topic,
          messages: [
            {
              key: eventId,
              value: JSON.stringify({
                eventId,
                eventName: event.name,
                occurredAt: event.occurredAt,
                payload: event.payload
              })
            }
          ]
        });
        this.logger.log(`Event published: ${event.name} -> ${topic}`);
        return;
      } catch (error) {
        if (attempt > this.retries) {
          await this.publishToDlq(topic, event, eventId, error as Error);
          throw error;
        }
        await this.sleep(this.retryBackoffMs * attempt);
      }
    }
  }

  async onModuleDestroy(): Promise<void> {
    if (this.producer) {
      await this.producer.disconnect();
      this.producer = null;
    }
  }

  private resolveTopic(eventName: string): string {
    return `${this.topicPrefix}.${eventName}`;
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

  private async publishToDlq<TPayload>(
    sourceTopic: string,
    event: DomainEvent<TPayload>,
    eventId: string,
    error: Error
  ): Promise<void> {
    if (!this.producer) {
      return;
    }
    const dlqTopic = `${sourceTopic}${this.dlqSuffix}`;
    await this.producer.send({
      topic: dlqTopic,
      messages: [
        {
          key: eventId,
          value: JSON.stringify({
            eventId,
            sourceTopic,
            failedAt: new Date().toISOString(),
            error: error.message,
            event
          })
        }
      ]
    });
    this.logger.error(`Event published to DLQ: ${event.name} -> ${dlqTopic}`);
  }

  private async sleep(ms: number): Promise<void> {
    await new Promise((resolve) => setTimeout(resolve, ms));
  }
}
