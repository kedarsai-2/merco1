import { Type } from 'class-transformer';
import { IsInt, IsUUID, Max, Min } from 'class-validator';

export class TrackArticlePublishedProcessedEventDto {
  @IsUUID()
  articleId!: string;

  @Type(() => Number)
  @IsInt()
  @Min(0)
  @Max(10000000)
  recipients!: number;
}
