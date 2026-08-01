import { Transform, Type } from 'class-transformer';
import { IsIn, IsInt, IsOptional, IsString, IsUUID, Max, MaxLength, Min } from 'class-validator';
import { FEED_TYPES, SUPPORTED_INTERESTS, SUPPORTED_LANGUAGE_CODES } from '../personalization.constants';

export type FeedType = (typeof FEED_TYPES)[number];

function toCsvArray(value: unknown): string[] {
  if (Array.isArray(value)) return value.map(String);
  if (typeof value !== 'string' || value.trim() === '') return [];
  return value
    .split(',')
    .map((entry) => entry.trim())
    .filter((entry) => entry.length > 0);
}

export class GetFeedQueryDto {
  // NOTE: userId is deliberately NOT a query field — it's derived from the
  // authenticated JWT subject (or omitted entirely for guests) in the
  // controller. Accepting it here would let any caller read another user's
  // personalized feed.

  /** Selects which ranking/filter strategy the shared feed query applies. */
  @IsOptional()
  @IsIn(FEED_TYPES)
  feedType?: FeedType;

  @IsOptional()
  @IsUUID()
  regionId?: string;

  /** Required when feedType='category' — filters by articles.category_id. */
  @IsOptional()
  @IsUUID()
  categoryId?: string;

  /** Required when feedType='state' — matched case-insensitively against regions.state_province. */
  @IsOptional()
  @IsString()
  @MaxLength(120)
  state?: string;

  /** Comma-separated ISO language codes, e.g. "en,te" — filters by regions.language_code. */
  @IsOptional()
  @Transform(({ value }) => toCsvArray(value))
  @IsIn(SUPPORTED_LANGUAGE_CODES, { each: true })
  languages?: string[];

  /** Comma-separated interest slugs, e.g. "politics,sports" — filters by categories.slug. Also the filter set used by feedType='followed'. */
  @IsOptional()
  @Transform(({ value }) => toCsvArray(value))
  @IsIn(SUPPORTED_INTERESTS, { each: true })
  interests?: string[];

  /** Free-text district/city — matched case-insensitively against regions.city. */
  @IsOptional()
  @IsString()
  @MaxLength(120)
  district?: string;

  /** Opaque cursor from a previous page's response — do not construct or parse. */
  @IsOptional()
  @IsString()
  @MaxLength(2000)
  cursor?: string;

  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(100)
  limit?: number;
}
