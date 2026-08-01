import { IsArray, IsIn, IsOptional, IsString, MaxLength, MinLength } from 'class-validator';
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
}
