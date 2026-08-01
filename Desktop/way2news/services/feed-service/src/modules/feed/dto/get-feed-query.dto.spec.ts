import { plainToInstance } from 'class-transformer';
import { validate } from 'class-validator';
import { GetFeedQueryDto } from './get-feed-query.dto';

async function validatePayload(payload: Record<string, unknown>) {
  const dto = plainToInstance(GetFeedQueryDto, payload);
  return { dto, errors: await validate(dto) };
}

describe('GetFeedQueryDto', () => {
  it('accepts an empty query (all filters optional; userId comes from the JWT, not this DTO)', async () => {
    const { errors } = await validatePayload({});
    expect(errors).toHaveLength(0);
  });

  // Note: the IDOR fix isn't enforceable at the plainToInstance layer — a
  // client-supplied `userId` field, if sent, is stripped by the global
  // ValidationPipe's `whitelist: true` (see main.ts) before this DTO is
  // even validated, and the controller never reads `query.userId` (it uses
  // `req.user.sub` instead). See FeedController/FeedService for the actual
  // enforcement.

  it('splits a comma-separated languages string into an array', async () => {
    const { dto, errors } = await validatePayload({ languages: 'en,te' });
    expect(errors).toHaveLength(0);
    expect(dto.languages).toEqual(['en', 'te']);
  });

  it('rejects an unsupported language code', async () => {
    const { errors } = await validatePayload({ languages: 'xx' });
    expect(errors.some((e) => e.property === 'languages')).toBe(true);
  });

  it('rejects an unsupported interest slug', async () => {
    const { errors } = await validatePayload({ interests: 'not-a-real-interest' });
    expect(errors.some((e) => e.property === 'interests')).toBe(true);
  });

  it('rejects a limit greater than 100', async () => {
    const { errors } = await validatePayload({ limit: '101' });
    expect(errors.some((e) => e.property === 'limit')).toBe(true);
  });

  it('accepts each supported feedType', async () => {
    for (const feedType of ['personalized', 'district', 'state', 'category', 'followed', 'video']) {
      const { errors } = await validatePayload({ feedType });
      expect(errors).toHaveLength(0);
    }
  });

  it('rejects an unsupported feedType', async () => {
    const { errors } = await validatePayload({ feedType: 'not-a-real-feed-type' });
    expect(errors.some((e) => e.property === 'feedType')).toBe(true);
  });

  it('accepts an opaque cursor string', async () => {
    const { errors } = await validatePayload({ cursor: 'b3BhcXVl' });
    expect(errors).toHaveLength(0);
  });

  it('accepts categoryId and state filters', async () => {
    const { errors } = await validatePayload({
      categoryId: '550e8400-e29b-41d4-a716-446655440000',
      state: 'Telangana'
    });
    expect(errors).toHaveLength(0);
  });

  it('rejects a malformed categoryId', async () => {
    const { errors } = await validatePayload({ categoryId: 'not-a-uuid' });
    expect(errors.some((e) => e.property === 'categoryId')).toBe(true);
  });
});
