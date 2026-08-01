import { IsDateString, IsOptional } from 'class-validator';

export class ApproveArticleDto {
  /** If provided (and in the future), the article is scheduled rather than immediately published. */
  @IsOptional()
  @IsDateString()
  scheduledPublishAt?: string;
}
