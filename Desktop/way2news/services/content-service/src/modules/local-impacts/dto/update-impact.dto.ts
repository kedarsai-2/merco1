import { Type } from 'class-transformer';
import {
  ArrayMaxSize,
  IsArray,
  IsIn,
  IsISO8601,
  IsOptional,
  IsString,
  Matches,
  MaxLength,
  MinLength,
  ValidateNested,
} from 'class-validator';
import { IMPACT_STATUSES, IMPACT_TYPES } from '../../articles/article.types';
import { ImpactLocationDto } from './impact-location.dto';

const PHONE_PATTERN = /^[0-9+\-()\s]{4,30}$/;

/** All fields optional — mirrors CreateImpactDto without adding @nestjs/mapped-types. */
export class UpdateImpactDto {
  @IsOptional()
  @IsIn(IMPACT_TYPES)
  impactType?: string;

  @IsOptional()
  @IsIn(IMPACT_STATUSES)
  status?: string;

  @IsOptional()
  @IsString()
  @MinLength(3)
  @MaxLength(500)
  title?: string;

  @IsOptional()
  @IsString()
  @MaxLength(2000)
  whoIsAffected?: string;

  @IsOptional()
  @IsISO8601()
  effectiveAt?: string;

  @IsOptional()
  @IsISO8601()
  deadlineAt?: string;

  @IsOptional()
  @IsISO8601()
  expiresAt?: string;

  @IsOptional()
  @IsString()
  @MaxLength(2000)
  @Matches(/^https?:\/\//i, { message: 'officialUrl must start with http:// or https://' })
  officialUrl?: string;

  @IsOptional()
  @IsString()
  @Matches(PHONE_PATTERN, { message: 'officialPhone may contain only digits, spaces, +, -, and parentheses' })
  officialPhone?: string;

  @IsOptional()
  @IsString()
  @MaxLength(200)
  officialContactName?: string;

  @IsOptional()
  @IsArray()
  @ArrayMaxSize(50)
  @ValidateNested({ each: true })
  @Type(() => ImpactLocationDto)
  locations?: ImpactLocationDto[];
}
