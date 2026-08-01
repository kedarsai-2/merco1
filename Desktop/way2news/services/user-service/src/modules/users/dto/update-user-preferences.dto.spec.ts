import { plainToInstance } from 'class-transformer';
import { validate } from 'class-validator';
import { UpdateUserPreferencesDto } from './update-user-preferences.dto';

async function validatePayload(payload: Record<string, unknown>) {
  const dto = plainToInstance(UpdateUserPreferencesDto, payload);
  return validate(dto);
}

describe('UpdateUserPreferencesDto', () => {
  it('accepts an empty payload (all fields optional)', async () => {
    const errors = await validatePayload({});
    expect(errors).toHaveLength(0);
  });

  it('accepts a fully populated, valid payload', async () => {
    const errors = await validatePayload({
      interests: ['politics', 'sports'],
      preferredLanguages: ['en', 'te'],
      district: 'Guntur',
      state: 'Andhra Pradesh',
    });
    expect(errors).toHaveLength(0);
  });

  it('rejects an interest that is not in the supported allow-list', async () => {
    const errors = await validatePayload({ interests: ['not-a-real-interest'] });
    expect(errors).toHaveLength(1);
    expect(errors[0].property).toBe('interests');
    expect(errors[0].constraints).toHaveProperty('isIn');
  });

  it('rejects a preferredLanguages code that is not supported', async () => {
    const errors = await validatePayload({ preferredLanguages: ['xx'] });
    expect(errors).toHaveLength(1);
    expect(errors[0].property).toBe('preferredLanguages');
    expect(errors[0].constraints).toHaveProperty('isIn');
  });

  it('rejects an empty-string district', async () => {
    const errors = await validatePayload({ district: '' });
    expect(errors).toHaveLength(1);
    expect(errors[0].property).toBe('district');
  });

  it('rejects a district longer than 120 characters', async () => {
    const errors = await validatePayload({ district: 'x'.repeat(121) });
    expect(errors).toHaveLength(1);
    expect(errors[0].property).toBe('district');
    expect(errors[0].constraints).toHaveProperty('maxLength');
  });

  it('rejects a non-string state value', async () => {
    const errors = await validatePayload({ state: 12345 });
    expect(errors).toHaveLength(1);
    expect(errors[0].property).toBe('state');
  });

  it('rejects a non-array interests value', async () => {
    const errors = await validatePayload({ interests: 'politics' });
    expect(errors.some((e) => e.property === 'interests')).toBe(true);
  });
});
