import { Transform } from 'class-transformer';
import { IsIn, IsOptional, IsString, IsUUID, MaxLength } from 'class-validator';
import { ArticleStatus } from '../article.types';
import { SUPPORTED_INTERESTS, SUPPORTED_LANGUAGE_CODES } from '../personalization.constants';

function toCsvArray(value: unknown): string[] {
  if (Array.isArray(value)) return value.map(String);
  if (typeof value !== 'string' || value.trim() === '') return [];
  return value
    .split(',')
    .map((entry) => entry.trim())
    .filter((entry) => entry.length > 0);
}

export class ListArticlesQueryDto {
  @IsOptional()
  @IsIn(['draft', 'pending_review', 'changes_requested', 'scheduled', 'published', 'unpublished', 'rejected', 'archived'])
  status?: ArticleStatus;

  @IsOptional()
  @IsUUID()
  authorId?: string;

  @IsOptional()
  @IsUUID()
  regionId?: string;

  @IsOptional()
  @IsUUID()
  categoryId?: string;

  /** Category slug, e.g. "horoscope" — filters by categories.slug (joins categories). */
  @IsOptional()
  @IsString()
  @MaxLength(100)
  categorySlug?: string;

  /** Zodiac sign for horoscope content, e.g. "aries" — filters articles.zodiac_sign. */
  @IsOptional()
  @IsIn([
    'aries', 'taurus', 'gemini', 'cancer', 'leo', 'virgo',
    'libra', 'scorpio', 'sagittarius', 'capricorn', 'aquarius', 'pisces',
  ])
  zodiacSign?: string;

  /** Comma-separated ISO language codes, e.g. "en,te" — filters by regions.language_code. */
  @IsOptional()
  @Transform(({ value }) => toCsvArray(value))
  @IsIn(SUPPORTED_LANGUAGE_CODES, { each: true })
  languages?: string[];

  /** Comma-separated interest slugs, e.g. "politics,sports" — filters by categories.slug. */
  @IsOptional()
  @Transform(({ value }) => toCsvArray(value))
  @IsIn(SUPPORTED_INTERESTS, { each: true })
  interests?: string[];

  /** Free-text district/city — matched case-insensitively against regions.city. */
  @IsOptional()
  @IsString()
  @MaxLength(120)
  district?: string;

  @IsOptional()
  @IsString()
  cursor?: string;

  @IsOptional()
  @IsString()
  limit?: string;
}
