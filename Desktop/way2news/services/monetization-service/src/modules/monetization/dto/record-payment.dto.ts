import { Type } from 'class-transformer';
import { IsIn, IsInt, IsString, IsUUID, Length, Max, Min } from 'class-validator';

export class RecordPaymentDto {
  @IsUUID()
  subscriptionId!: string;

  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(10000000)
  amountInr!: number;

  @IsIn(['completed', 'failed', 'refunded'])
  status!: 'completed' | 'failed' | 'refunded';

  @IsString()
  @Length(2, 50)
  paymentProvider!: string;

  @IsString()
  @Length(3, 120)
  providerPaymentId!: string;
}
