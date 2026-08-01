import { plainToInstance } from 'class-transformer';
import { validate } from 'class-validator';
import { ListArticlesQueryDto } from './list-articles-query.dto';

async function validatePayload(payload: Record<string, unknown>) {
  const dto = plainToInstance(ListArticlesQueryDto, payload);
  return { dto, errors: await validate(dto) };
}

describe('ListArticlesQueryDto', () => {
  it('accepts an empty query (all filters optional)', async () => {
    const { errors } = await validatePayload({});
    expect(errors).toHaveLength(0);
  });

  it('splits a comma-separated languages string into an array', async () => {
    const { dto, errors } = await validatePayload({ languages: 'en,te' });
    expect(errors).toHaveLength(0);
    expect(dto.languages).toEqual(['en', 'te']);
  });

  it('splits a comma-separated interests string into an array, trimming whitespace', async () => {
    const { dto, errors } = await validatePayload({ interests: 'politics, sports' });
    expect(errors).toHaveLength(0);
    expect(dto.interests).toEqual(['politics', 'sports']);
  });

  it('rejects a language code that is not supported', async () => {
    const { errors } = await validatePayload({ languages: 'en,xx' });
    expect(errors.some((e) => e.property === 'languages')).toBe(true);
  });

  it('rejects an interest slug that is not supported', async () => {
    const { errors } = await validatePayload({ interests: 'not-a-real-interest' });
    expect(errors.some((e) => e.property === 'interests')).toBe(true);
  });

  it('accepts a district string within the length limit', async () => {
    const { errors } = await validatePayload({ district: 'Guntur' });
    expect(errors).toHaveLength(0);
  });

  it('rejects a district longer than 120 characters', async () => {
    const { errors } = await validatePayload({ district: 'x'.repeat(121) });
    expect(errors.some((e) => e.property === 'district')).toBe(true);
  });

  it('rejects an invalid regionId (not a UUID)', async () => {
    const { errors } = await validatePayload({ regionId: 'not-a-uuid' });
    expect(errors.some((e) => e.property === 'regionId')).toBe(true);
  });
});
