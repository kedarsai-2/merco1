import { IsBoolean, IsOptional, IsString, IsUUID, Length, MinLength } from 'class-validator';

export class CreateArticleDto {
  @IsString()
  @Length(5, 500)
  title!: string;

  @IsOptional()
  @IsString()
  excerpt?: string;

  @IsString()
  @MinLength(100)
  content!: string;

  @IsUUID()
  authorId!: string;

  @IsUUID()
  publisherId!: string;

  @IsUUID()
  regionId!: string;

  @IsUUID()
  categoryId!: string;

  @IsOptional()
  @IsBoolean()
  breaking?: boolean;

  @IsOptional()
  @IsBoolean()
  featured?: boolean;
}
