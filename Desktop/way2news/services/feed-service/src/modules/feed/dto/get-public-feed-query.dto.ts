import { Transform, Type } from 'class-transformer';
import { IsIn, IsInt, IsOptional, IsString, Max, MaxLength, Min } from 'class-validator';
import { SUPPORTED_LANGUAGE_CODES } from '../personalization.constants';

function toCsvArray(value: unknown): string[] {
  if (Array.isArray(value)) return value.map(String);
  if (typeof value !== 'string' || value.trim() === '') return [];
  return value
    .split(',')
    .map((entry) => entry.trim())
    .filter((entry) => entry.length > 0);
}

/** Query shape for the non-personalized, guest-safe /feed/trending and /feed/breaking routes. */
export class GetPublicFeedQueryDto {
  @IsOptional()
  @Transform(({ value }) => toCsvArray(value))
  @IsIn(SUPPORTED_LANGUAGE_CODES, { each: true })
  languages?: string[];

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
