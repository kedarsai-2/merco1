import { IsUUID } from 'class-validator';

export class ListLocalitiesQueryDto {
  @IsUUID()
  mandalId!: string;
}
