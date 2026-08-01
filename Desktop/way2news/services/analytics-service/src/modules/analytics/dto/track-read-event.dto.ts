import { Type } from 'class-transformer';
import { IsInt, IsUUID, Max, Min } from 'class-validator';

export class TrackReadEventDto {
  @IsUUID()
  userId!: string;

  @IsUUID()
  articleId!: string;

  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(7200)
  readDurationSeconds!: number;
}
