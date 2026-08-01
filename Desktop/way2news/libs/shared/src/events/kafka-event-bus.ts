import { Injectable, Logger } from '@nestjs/common';
import { DomainEvent, EventPublisher } from './event-publisher.interface';

export interface KafkaConfig {
  brokers: string[];
  clientId: string;
  topicPrefix: string;
  producerConfig?: Record<string, unknown>;
  consumerConfig?: Record<string, unknown>;
  producerMaxRetries?: number;
  producerRetryBackoffMs?: number;
  producerRequestTimeoutMs?: number;
  consumerGroupId?: string;
}

export interface DLQConfig {
  topicSuffix: string;
  maxRetries: number;
}

export interface ConsumerMessage<T> {
  key: string;
  value: T;
  topic: string;
  partition: number;
  offset: number;
  timestamp: string;
}

export type MessageHandler<T> = (
  message: ConsumerMessage<T>,
) => Promise<void>;

export interface EventConsumer<T = Record<string, unknown>> {
  topic: string;
  handler: MessageHandler<T>;
  dlqConfig?: Partial<DLQConfig>;
}

export interface DeadLetterMessage<T> {
  originalTopic: string;
  originalKey: string;
  payload: T;
  error: string;
  attempts: number;
  firstAttemptAt: string;
  lastAttemptAt: string;
}

@Injectable()
export class KafkaEventBus implements EventPublisher {
  private readonly logger = new Logger(KafkaEventBus.name);

  async publish<TPayload>(event: DomainEvent<TPayload>): Promise<void> {
    const topic = this.resolveTopic(event.name);
    this.logger.log(
      JSON.stringify({
        level: 'info',
        event: 'publish',
        topic,
        eventName: event.name,
        occurredAt: event.occurredAt,
      }),
    );
  }

  async publishMany<TPayload>(events: DomainEvent<TPayload>[]): Promise<void> {
    for (const event of events) {
      await this.publish(event);
    }
  }

  private resolveTopic(eventName: string): string {
    const prefix = process.env.KAFKA_TOPIC_PREFIX ?? 'way2news';
    return `${prefix}.${eventName}`;
  }
}

export { EVENT_PUBLISHER, EVENT_SCHEMA_VALIDATOR, IDEMPOTENCY_CACHE, DLQ_TOPIC_SUFFIX, RETRY_TOPIC_SUFFIX, KAFKA_CONFIG, DLQ_CONFIG } from './events.constants';
