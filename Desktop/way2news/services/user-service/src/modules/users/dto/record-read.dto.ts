import { IsInt, IsOptional, IsUUID, Min } from 'class-validator';

export class RecordReadDto {
  @IsUUID()
  articleId!: string;

  @IsOptional()
  @IsInt()
  @Min(0)
  readDurationSeconds?: number;
}
