import { IsIn, IsOptional, IsString, MaxLength } from 'class-validator';
import { VERIFICATION_STATES, VerificationState } from '../article.types';

export class UpdateVerificationDto {
  @IsIn(VERIFICATION_STATES)
  verificationState!: VerificationState;

  @IsOptional()
  @IsString()
  @MaxLength(2000)
  reason?: string;
}
