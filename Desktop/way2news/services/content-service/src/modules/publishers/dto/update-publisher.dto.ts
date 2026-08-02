import { IsBoolean, IsIn, IsOptional, IsString, Matches, MaxLength, MinLength } from 'class-validator';
import { VERIFICATION_STATES } from '../../articles/article.types';

export class UpdatePublisherDto {
  @IsOptional()
  @IsString()
  @MinLength(2)
  @MaxLength(300)
  name?: string;

  @IsOptional()
  @IsString()
  @MaxLength(1000)
  @Matches(/^https?:\/\//i, { message: 'logoUrl must start with http:// or https://' })
  logoUrl?: string;

  @IsOptional()
  @IsIn(VERIFICATION_STATES)
  sourceType?: string;

  @IsOptional()
  @IsString()
  @MaxLength(1000)
  @Matches(/^https?:\/\//i, { message: 'websiteUrl must start with http:// or https://' })
  websiteUrl?: string;

  @IsOptional()
  @IsString()
  @MaxLength(2000)
  description?: string;

  @IsOptional()
  @IsBoolean()
  isActive?: boolean;
}
