import { AnalyticsService } from './analytics.service';

function buildService() {
  const repository = {
    insertDifferentiationEvent: jest.fn().mockResolvedValue(undefined),
  } as unknown as any;
  const eventPublisher = { publish: jest.fn() } as unknown as any;
  const service = new AnalyticsService(repository, eventPublisher);
  return { service, repository };
}

describe('AnalyticsService.trackDifferentiationEvent PII sanitization', () => {
  it('persists whitelisted enum-like metadata unchanged', async () => {
    const { service, repository } = buildService();
    await service.trackDifferentiationEvent({
      eventType: 'why_story_preference_changed',
      articleId: 'article-1',
      eventData: { actionTaken: 'SHOW_FEWER' },
    });
    expect(repository.insertDifferentiationEvent).toHaveBeenCalledWith(
      expect.objectContaining({ eventData: { actionTaken: 'SHOW_FEWER' } }),
    );
  });

  it('strips PII-ish keys (email, token, coordinates, interest names, article text)', async () => {
    const { service, repository } = buildService();
    await service.trackDifferentiationEvent({
      eventType: 'trust_indicator_opened',
      eventData: {
        email: 'a@b.com',
        authToken: 'secret',
        lat: 17.3,
        lng: 78.4,
        interestName: 'politics',
        articleBody: 'full text...',
        verificationState: 'VERIFIED_SOURCE',
      },
    });
    const call = repository.insertDifferentiationEvent.mock.calls[0][0];
    expect(call.eventData).toEqual({ verificationState: 'VERIFIED_SOURCE' });
  });

  it('drops nested objects and truncates long strings', async () => {
    const { service, repository } = buildService();
    await service.trackDifferentiationEvent({
      eventType: 'local_impact_opened',
      eventData: {
        nested: { a: 1 },
        code: 'x'.repeat(200),
      },
    });
    const call = repository.insertDifferentiationEvent.mock.calls[0][0];
    expect(call.eventData.nested).toBeUndefined();
    expect((call.eventData.code as string).length).toBe(60);
  });
});
