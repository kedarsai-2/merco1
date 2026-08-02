import { computeFeedReason, FeedReasonParams } from './feed-reason.util';

const baseParams: FeedReasonParams = { feedType: 'personalized' };

describe('computeFeedReason', () => {
  it('returns BREAKING_NEWS and no actions when the article is breaking, overriding all else', () => {
    const reason = computeFeedReason(
      { breaking: true, featured: true, localityId: 'loc-1', mandalId: 'mandal-1' },
      { ...baseParams, localityId: 'loc-1', interests: ['politics'], district: 'Guntur' },
    );
    expect(reason.reasonCode).toBe('BREAKING_NEWS');
    expect(reason.availableActions).toEqual([]);
  });

  it('returns SELECTED_LOCALITY with the locality name when localityId matches', () => {
    const reason = computeFeedReason(
      { breaking: false, featured: false, localityId: 'loc-1' },
      { ...baseParams, localityId: 'loc-1', localityName: 'Himayatnagar' },
    );
    expect(reason.reasonCode).toBe('SELECTED_LOCALITY');
    expect(reason.displayParameters).toEqual({ localityName: 'Himayatnagar' });
    expect(reason.availableActions).toContain('CHANGE_LOCATION');
  });

  it('returns SELECTED_MANDAL when mandal matches but not locality', () => {
    const reason = computeFeedReason(
      { breaking: false, featured: false, mandalId: 'mandal-1', localityId: 'other-loc' },
      { ...baseParams, localityId: 'loc-1', mandalId: 'mandal-1', mandalName: 'Serilingampally' },
    );
    expect(reason.reasonCode).toBe('SELECTED_MANDAL');
    expect(reason.displayParameters).toEqual({ mandalName: 'Serilingampally' });
  });

  it('returns FOLLOWED_TOPIC with the first interest when interests are active', () => {
    const reason = computeFeedReason(
      { breaking: false, featured: false },
      { ...baseParams, interests: ['sports', 'politics'] },
    );
    expect(reason.reasonCode).toBe('FOLLOWED_TOPIC');
    expect(reason.displayParameters).toEqual({ topicName: 'sports' });
    expect(reason.availableActions).toContain('MANAGE_TOPICS');
  });

  it('returns GENERAL_FEED with SHOW_FEWER when no specific signal applies', () => {
    const reason = computeFeedReason({ breaking: false, featured: false }, baseParams);
    expect(reason.reasonCode).toBe('GENERAL_FEED');
    expect(reason.availableActions).toEqual(['SHOW_FEWER']);
  });

  it('never includes userId, raw scores, or internal weights in any field', () => {
    const reason = computeFeedReason(
      { breaking: false, featured: true, localityId: 'loc-1' },
      { ...baseParams, localityId: 'loc-1', localityName: 'Kukatpally' },
    );
    const serialized = JSON.stringify(reason);
    expect(serialized).not.toMatch(/userId/i);
    expect(serialized).not.toMatch(/score/i);
    expect(serialized).not.toMatch(/weight/i);
    // Only whitelisted display keys are present.
    for (const key of Object.keys(reason.displayParameters)) {
      expect(['localityName', 'mandalName', 'districtName', 'stateName', 'topicName', 'languageCode']).toContain(key);
    }
  });

  it('displayParameters only contain externally-visible request values', () => {
    const reason = computeFeedReason(
      { breaking: false, featured: false },
      { ...baseParams, district: 'Krishna' },
    );
    expect(reason.reasonCode).toBe('SELECTED_DISTRICT');
    expect(reason.displayParameters).toEqual({ districtName: 'Krishna' });
  });
});
