import { KafkaEventConsumer } from './kafka-event.consumer';

describe('KafkaEventConsumer', () => {
  const createRepositoryMock = () => ({
    isEventConsumed: jest.fn(),
    insertEvent: jest.fn(),
    markEventConsumed: jest.fn(),
    incrementArticleViews: jest.fn()
  });

  const createConsumer = (repoMock: ReturnType<typeof createRepositoryMock>) => {
    process.env.KAFKA_CONSUMER_RETRIES = '0';
    const consumer = new KafkaEventConsumer(repoMock as any);
    return consumer as any;
  };

  beforeEach(() => {
    jest.clearAllMocks();
  });

  afterEach(() => {
    delete process.env.KAFKA_CONSUMER_RETRIES;
  });

  it('records user.read_article event and marks it consumed', async () => {
    const repo = createRepositoryMock();
    repo.isEventConsumed.mockResolvedValue(false);
    repo.insertEvent.mockResolvedValue(undefined);
    repo.incrementArticleViews.mockResolvedValue(undefined);
    repo.markEventConsumed.mockResolvedValue(undefined);

    const consumer = createConsumer(repo);
    consumer.producer = { send: jest.fn() };

    await consumer.handleMessage(
      'nexvaani.user.read_article',
      0,
      '10',
      JSON.stringify({
        eventId: 'evt-1',
        eventName: 'user.read_article',
        occurredAt: '2026-01-01T00:00:00.000Z',
        payload: {
          userId: 'u-1',
          articleId: 'a-1',
          readDurationSeconds: 55
        }
      })
    );

    expect(repo.insertEvent).toHaveBeenCalledWith({
      eventType: 'user.read_article',
      userId: 'u-1',
      articleId: 'a-1',
      payload: {
        userId: 'u-1',
        articleId: 'a-1',
        readDurationSeconds: 55
      },
      occurredAt: '2026-01-01T00:00:00.000Z'
    });
    expect(repo.incrementArticleViews).toHaveBeenCalledWith('a-1');
    expect(repo.markEventConsumed).toHaveBeenCalledWith({
      eventId: 'evt-1',
      topic: 'nexvaani.user.read_article',
      partition: 0,
      offset: '10'
    });
  });

  it('skips processing when event is already consumed', async () => {
    const repo = createRepositoryMock();
    repo.isEventConsumed.mockResolvedValue(true);

    const consumer = createConsumer(repo);

    await consumer.handleMessage(
      'nexvaani.notification.sent',
      1,
      '20',
      JSON.stringify({
        eventId: 'evt-dup',
        eventName: 'notification.sent',
        payload: { userId: 'u-1' }
      })
    );

    expect(repo.insertEvent).not.toHaveBeenCalled();
    expect(repo.markEventConsumed).not.toHaveBeenCalled();
  });

  it('routes invalid json payload to DLQ', async () => {
    const repo = createRepositoryMock();
    const send = jest.fn().mockResolvedValue(undefined);

    const consumer = createConsumer(repo);
    consumer.producer = { send };

    await consumer.handleMessage('nexvaani.notification.sent', 2, '30', '{bad-json');

    expect(send).toHaveBeenCalledTimes(1);
    expect(send.mock.calls[0][0].topic).toBe('nexvaani.notification.sent.dlq');
    expect(repo.insertEvent).not.toHaveBeenCalled();
    expect(repo.markEventConsumed).not.toHaveBeenCalled();
  });

  it('routes unsupported events to DLQ', async () => {
    const repo = createRepositoryMock();
    repo.isEventConsumed.mockResolvedValue(false);
    const send = jest.fn().mockResolvedValue(undefined);

    const consumer = createConsumer(repo);
    consumer.producer = { send };

    await consumer.handleMessage(
      'nexvaani.unknown.event',
      0,
      '40',
      JSON.stringify({
        eventId: 'evt-unknown',
        eventName: 'unknown.event',
        payload: { foo: 'bar' }
      })
    );

    expect(send).toHaveBeenCalledTimes(1);
    expect(send.mock.calls[0][0].topic).toBe('nexvaani.unknown.event.dlq');
    expect(repo.markEventConsumed).not.toHaveBeenCalled();
  });
});
