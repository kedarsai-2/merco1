import { IsBoolean, IsOptional, IsString, IsUUID, Length } from 'class-validator';

export class ArticlePublishedEventDto {
  @IsUUID()
  articleId!: string;

  @IsString()
  @Length(5, 500)
  title!: string;

  @IsString()
  @Length(5, 500)
  excerpt!: string;

  @IsUUID()
  @IsOptional()
  regionId?: string;

  @IsOptional()
  @IsBoolean()
  breaking?: boolean;

  @IsOptional()
  @IsString()
  imageUrl?: string;
}
