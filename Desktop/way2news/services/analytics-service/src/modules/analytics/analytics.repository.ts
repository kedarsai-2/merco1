import { Inject, Injectable } from '@nestjs/common';
import { Pool } from 'pg';
import { PG_POOL } from '../database/database.constants';
import { AnalyticsEventType, DashboardMetrics } from './analytics.types';

@Injectable()
export class AnalyticsRepository {
  constructor(@Inject(PG_POOL) private readonly pool: Pool) {}

  async initSchema(): Promise<void> {
    await this.pool.query('CREATE EXTENSION IF NOT EXISTS pgcrypto;');
    await this.pool.query(`
      CREATE TABLE IF NOT EXISTS analytics_events (
        id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
        event_type VARCHAR(100) NOT NULL,
        user_id UUID,
        article_id UUID,
        payload JSONB NOT NULL DEFAULT '{}'::jsonb,
        occurred_at TIMESTAMPTZ NOT NULL,
        created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
      );
    `);

    await this.pool.query(`
      CREATE INDEX IF NOT EXISTS idx_analytics_events_type_occurred
      ON analytics_events(event_type, occurred_at DESC);
    `);

    await this.pool.query(`
      CREATE TABLE IF NOT EXISTS differentiation_events (
        id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
        event_type VARCHAR(60) NOT NULL,
        article_id UUID,
        session_id VARCHAR(255),
        user_id UUID,
        event_data JSONB NOT NULL DEFAULT '{}',
        created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
      );
    `);
    await this.pool.query(`
      CREATE INDEX IF NOT EXISTS idx_diff_events_type_created
      ON differentiation_events(event_type, created_at DESC);
    `);
    await this.pool.query(`
      CREATE INDEX IF NOT EXISTS idx_diff_events_article
      ON differentiation_events(article_id) WHERE article_id IS NOT NULL;
    `);
  }

  async insertDifferentiationEvent(params: {
    eventType: string;
    articleId?: string | null;
    sessionId?: string | null;
    userId?: string | null;
    eventData: Record<string, unknown>;
  }): Promise<void> {
    await this.pool.query(
      `
      INSERT INTO differentiation_events(event_type, article_id, session_id, user_id, event_data)
      VALUES ($1, $2, $3, $4, $5::jsonb);
      `,
      [
        params.eventType,
        params.articleId ?? null,
        params.sessionId ?? null,
        params.userId ?? null,
        JSON.stringify(params.eventData ?? {}),
      ]
    );
  }

  async insertEvent(params: {
    eventType: AnalyticsEventType;
    userId?: string;
    articleId?: string;
    payload: Record<string, unknown>;
    occurredAt: string;
  }): Promise<void> {
    await this.pool.query(
      `
      INSERT INTO analytics_events(event_type, user_id, article_id, payload, occurred_at)
      VALUES ($1, $2, $3, $4::jsonb, $5);
      `,
      [
        params.eventType,
        params.userId ?? null,
        params.articleId ?? null,
        JSON.stringify(params.payload),
        params.occurredAt
      ]
    );
  }

  /**
   * content-service owns the `articles` table but doesn't see individual
   * read events — this consumer does, via the `user.read_article` topic.
   * Reachable directly because every service shares one physical database
   * (see content-service's ArticlesRepository for the same convention).
   * Safe to call once per delivered event: the caller (KafkaEventConsumer)
   * already dedupes on eventId via consumed_kafka_events before this runs.
   */
  async incrementArticleViews(articleId: string): Promise<void> {
    await this.pool.query(`UPDATE articles SET views_count = views_count + 1 WHERE id = $1;`, [articleId]);
  }

  async isEventConsumed(eventId: string): Promise<boolean> {
    const result = await this.pool.query(
      `
      SELECT 1
      FROM consumed_kafka_events
      WHERE event_id = $1
      LIMIT 1;
      `,
      [eventId]
    );
    return (result.rowCount ?? 0) > 0;
  }

  async markEventConsumed(params: {
    eventId: string;
    topic: string;
    partition: number;
    offset: string;
  }): Promise<void> {
    await this.pool.query(
      `
      INSERT INTO consumed_kafka_events(event_id, topic, partition, offset)
      VALUES ($1, $2, $3, $4)
      ON CONFLICT (event_id) DO NOTHING;
      `,
      [params.eventId, params.topic, params.partition, params.offset]
    );
  }

  async getDashboardMetrics(): Promise<DashboardMetrics> {
    const [reads, uniqueReaders, avgDuration, notifications] = await Promise.all([
      this.pool.query(
        `
        SELECT COUNT(*)::int AS count
        FROM analytics_events
        WHERE event_type = 'user.read_article'
          AND occurred_at >= NOW() - INTERVAL '24 hours';
        `
      ),
      this.pool.query(
        `
        SELECT COUNT(DISTINCT user_id)::int AS count
        FROM analytics_events
        WHERE event_type = 'user.read_article'
          AND occurred_at >= NOW() - INTERVAL '24 hours';
        `
      ),
      this.pool.query(
        `
        SELECT COALESCE(AVG((payload->>'readDurationSeconds')::numeric), 0)::float AS avg
        FROM analytics_events
        WHERE event_type = 'user.read_article'
          AND occurred_at >= NOW() - INTERVAL '24 hours';
        `
      ),
      this.pool.query(
        `
        SELECT COUNT(*)::int AS count
        FROM analytics_events
        WHERE event_type = 'notification.sent'
          AND occurred_at >= NOW() - INTERVAL '24 hours';
        `
      )
    ]);

    return {
      totalReads24h: reads.rows[0].count as number,
      uniqueReaders24h: uniqueReaders.rows[0].count as number,
      avgReadDurationSeconds24h: avgDuration.rows[0].avg as number,
      notificationsSent24h: notifications.rows[0].count as number
    };
  }
}
