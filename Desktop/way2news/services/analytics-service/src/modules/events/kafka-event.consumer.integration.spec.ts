import { Kafka } from 'kafkajs';
import { KafkaEventConsumer } from './kafka-event.consumer';

const runKafkaIntegration =
  process.env.RUN_KAFKA_IT === 'true' ? describe : describe.skip;

runKafkaIntegration('KafkaEventConsumer integration', () => {
  const prefix = `way2news-it-${Date.now()}`;
  const topic = `${prefix}.user.read_article`;
  const brokers = (process.env.KAFKA_BROKERS ?? 'localhost:9092')
    .split(',')
    .map((value) => value.trim())
    .filter(Boolean);

  const repositoryMock = {
    isEventConsumed: jest.fn(),
    insertEvent: jest.fn(),
    markEventConsumed: jest.fn(),
  };

  const kafka = new Kafka({
    clientId: 'analytics-kafka-it-producer',
    brokers,
  });
  const producer = kafka.producer();

  let consumer: KafkaEventConsumer;

  beforeAll(async () => {
    process.env.KAFKA_ENABLED = 'true';
    process.env.KAFKA_CONSUMER_ENABLED = 'true';
    process.env.KAFKA_TOPIC_PREFIX = prefix;
    process.env.KAFKA_ANALYTICS_GROUP_ID = `analytics-it-${Date.now()}`;
    process.env.KAFKA_CONSUMER_RETRIES = '1';
    process.env.KAFKA_CONSUMER_RETRY_BACKOFF_MS = '100';
    process.env.KAFKA_DLQ_SUFFIX = '.dlq';

    repositoryMock.isEventConsumed.mockResolvedValue(false);
    repositoryMock.insertEvent.mockResolvedValue(undefined);
    repositoryMock.markEventConsumed.mockResolvedValue(undefined);

    consumer = new KafkaEventConsumer(repositoryMock as any);
    await consumer.onModuleInit();
    await producer.connect();
  }, 30000);

  afterAll(async () => {
    await producer.disconnect();
    await consumer.onModuleDestroy();
  });

  it('consumes and persists user.read_article event', async () => {
    await producer.send({
      topic,
      messages: [
        {
          key: 'evt-integration-1',
          value: JSON.stringify({
            eventId: 'evt-integration-1',
            eventName: 'user.read_article',
            occurredAt: '2026-01-01T00:00:00.000Z',
            payload: {
              userId: '11111111-1111-1111-1111-111111111111',
              articleId: '22222222-2222-2222-2222-222222222222',
              readDurationSeconds: 35,
            },
          }),
        },
      ],
    });

    await waitFor(
      () => repositoryMock.insertEvent.mock.calls.length > 0,
      15000,
      250,
    );

    expect(repositoryMock.insertEvent).toHaveBeenCalledWith(
      expect.objectContaining({
        eventType: 'user.read_article',
        userId: '11111111-1111-1111-1111-111111111111',
        articleId: '22222222-2222-2222-2222-222222222222',
      }),
    );
    expect(repositoryMock.markEventConsumed).toHaveBeenCalled();
  }, 25000);
});

async function waitFor(
  predicate: () => boolean,
  timeoutMs: number,
  intervalMs: number,
): Promise<void> {
  const started = Date.now();
  while (Date.now() - started < timeoutMs) {
    if (predicate()) {
      return;
    }
    await new Promise((resolve) => setTimeout(resolve, intervalMs));
  }
  throw new Error(`Condition not met within ${timeoutMs}ms`);
}
