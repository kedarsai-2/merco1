import { Type } from 'class-transformer';
import { IsInt, IsUUID, Max, Min } from 'class-validator';

export class RecordReadDto {
  // userId is derived from the authenticated JWT subject in the controller,
  // not accepted from the client — see GetFeedQueryDto for why.

  @IsUUID()
  articleId!: string;

  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(7200)
  readDurationSeconds!: number;
}
