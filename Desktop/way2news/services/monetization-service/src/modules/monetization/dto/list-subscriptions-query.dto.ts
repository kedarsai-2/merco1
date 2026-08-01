import { IsOptional, IsUUID } from 'class-validator';

export class ListSubscriptionsQueryDto {
  @IsOptional()
  @IsUUID()
  userId?: string;
}
