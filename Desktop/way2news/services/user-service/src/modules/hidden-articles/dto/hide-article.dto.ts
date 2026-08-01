import { IsIn, IsOptional } from 'class-validator';

/** Free-text reason kept short and enumerable — matches "not interested" UX patterns, not open text. */
const HIDE_REASONS = ['not_interested', 'seen_already', 'irrelevant', 'other'] as const;

export class HideArticleDto {
  @IsOptional()
  @IsIn(HIDE_REASONS)
  reason?: (typeof HIDE_REASONS)[number];
}
