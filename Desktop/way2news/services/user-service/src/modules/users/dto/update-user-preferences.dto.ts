import { ArrayMaxSize, IsArray, IsIn, IsOptional, IsString, IsUUID, MaxLength, MinLength } from 'class-validator';
import { SUPPORTED_INTERESTS, SUPPORTED_LANGUAGE_CODES } from '../personalization.constants';

export class UpdateUserPreferencesDto {
  @IsOptional()
  @IsArray()
  @IsIn(SUPPORTED_INTERESTS, { each: true })
  interests?: string[];

  @IsOptional()
  @IsArray()
  @IsIn(SUPPORTED_LANGUAGE_CODES, { each: true })
  preferredLanguages?: string[];

  @IsOptional()
  @IsString()
  @MinLength(1)
  @MaxLength(120)
  district?: string;

  @IsOptional()
  @IsString()
  @MinLength(1)
  @MaxLength(120)
  state?: string;

  @IsOptional()
  @IsUUID()
  mandalId?: string;

  @IsOptional()
  @IsUUID()
  localityId?: string;

  /**
   * Category slugs the reader has asked to see less of ("Show fewer like this").
   * Append-only server-side and capped at 20 entries. Validated against the
   * known interest set so arbitrary strings cannot be injected.
   */
  @IsOptional()
  @IsArray()
  @ArrayMaxSize(20)
  @IsIn(SUPPORTED_INTERESTS, { each: true })
  suppressedCategorySlugs?: string[];
}
