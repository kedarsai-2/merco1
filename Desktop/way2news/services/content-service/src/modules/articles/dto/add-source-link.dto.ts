import { IsBoolean, IsInt, IsOptional, IsString, Matches, MaxLength, Min } from 'class-validator';

export class AddSourceLinkDto {
  @IsString()
  @MaxLength(2000)
  @Matches(/^https?:\/\//i, { message: 'url must start with http:// or https://' })
  url!: string;

  @IsOptional()
  @IsString()
  @MaxLength(300)
  label?: string;

  @IsOptional()
  @IsBoolean()
  isPrimary?: boolean;

  @IsOptional()
  @IsInt()
  @Min(0)
  sortOrder?: number;
}
