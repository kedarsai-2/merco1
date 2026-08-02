import {
  IsIn,
  IsObject,
  IsOptional,
  IsString,
  IsUUID,
  MaxLength,
} from 'class-validator';

export const DIFFERENTIATION_EVENT_TYPES = [
  'trust_indicator_opened',
  'supporting_source_opened',
  'correction_history_opened',
  'why_story_opened',
  'why_story_preference_changed',
  'local_impact_opened',
  'local_impact_official_source_opened',
] as const;

export type DifferentiationEventType = (typeof DIFFERENTIATION_EVENT_TYPES)[number];

export class TrackDifferentiationEventDto {
  @IsIn(DIFFERENTIATION_EVENT_TYPES)
  eventType!: DifferentiationEventType;

  @IsOptional()
  @IsUUID()
  articleId?: string;

  @IsOptional()
  @IsString()
  @MaxLength(255)
  sessionId?: string;

  @IsOptional()
  @IsUUID()
  userId?: string;

  /**
   * Non-identifying metadata only. The service strips any PII-ish keys before
   * persistence (see AnalyticsService.trackDifferentiationEvent).
   */
  @IsOptional()
  @IsObject()
  eventData?: Record<string, unknown>;
}
