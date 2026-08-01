import { Inject, Injectable } from '@nestjs/common';
import { Pool } from 'pg';
import { PG_POOL } from '../database/database.constants';
import {
  CreateNotificationPayload,
  NotificationChannel,
  NotificationRecord,
  NotificationStatus
} from './notification.types';

@Injectable()
export class NotificationsRepository {
  constructor(@Inject(PG_POOL) private readonly pool: Pool) {}

  async initSchema(): Promise<void> {
    await this.pool.query('CREATE EXTENSION IF NOT EXISTS pgcrypto;');
    await this.pool.query(`
      CREATE TABLE IF NOT EXISTS notifications (
        id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
        user_id UUID NOT NULL,
        article_id UUID,
        title VARCHAR(120) NOT NULL,
        message VARCHAR(500) NOT NULL,
        channel VARCHAR(20) NOT NULL,
        status VARCHAR(20) NOT NULL DEFAULT 'pending',
        retry_count INT NOT NULL DEFAULT 0,
        last_error TEXT,
        created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
        sent_at TIMESTAMPTZ
      );
    `);

    await this.pool.query(`
      CREATE INDEX IF NOT EXISTS idx_notifications_user_created
      ON notifications(user_id, created_at DESC);
    `);

    await this.pool.query(`
      CREATE TABLE IF NOT EXISTS notification_delivery_log (
        id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
        notification_id UUID NOT NULL REFERENCES notifications(id) ON DELETE CASCADE,
        attempt INT NOT NULL,
        status VARCHAR(20) NOT NULL,
        error TEXT,
        delivered_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
      );
    `);
  }

  private static readonly PROJECTION = `
        id,
        user_id AS "userId",
        article_id AS "articleId",
        title,
        message,
        channel,
        status,
        retry_count AS "retryCount",
        last_error AS "lastError",
        is_read AS "isRead",
        read_at AS "readAt",
        created_at AS "createdAt",
        sent_at AS "sentAt",
        idempotency_key AS "idempotencyKey"`;

  /**
   * Creates a notification. When `idempotencyKey` is set, the INSERT is a
   * no-op on conflict and the existing row is returned — this prevents
   * duplicate push notifications for the same article-published event.
   */
  async create(payload: CreateNotificationPayload): Promise<NotificationRecord | null> {
    if (payload.idempotencyKey) {
      const result = await this.pool.query(
        `
        INSERT INTO notifications(user_id, article_id, title, message, channel, idempotency_key)
        VALUES($1, $2, $3, $4, $5, $6)
        ON CONFLICT (idempotency_key) WHERE idempotency_key IS NOT NULL DO NOTHING
        RETURNING ${NotificationsRepository.PROJECTION};
        `,
        [payload.userId, payload.articleId ?? null, payload.title, payload.message, payload.channel, payload.idempotencyKey]
      );
      // ON CONFLICT DO NOTHING returns zero rows — treat as "already delivered"
      return (result.rows[0] as NotificationRecord | undefined) ?? null;
    }

    const result = await this.pool.query(
      `
      INSERT INTO notifications(user_id, article_id, title, message, channel)
      VALUES($1, $2, $3, $4, $5)
      RETURNING ${NotificationsRepository.PROJECTION};
      `,
      [payload.userId, payload.articleId ?? null, payload.title, payload.message, payload.channel]
    );
    return result.rows[0] as NotificationRecord;
  }

  async list(filters: {
    userId: string;
    channel?: NotificationChannel;
    status?: NotificationStatus;
  }): Promise<NotificationRecord[]> {
    const values: unknown[] = [filters.userId];
    const clauses: string[] = ['user_id = $1'];

    if (filters.channel) {
      values.push(filters.channel);
      clauses.push(`channel = $${values.length}`);
    }

    if (filters.status) {
      values.push(filters.status);
      clauses.push(`status = $${values.length}`);
    }

    const query = `
      SELECT ${NotificationsRepository.PROJECTION}
      FROM notifications
      WHERE ${clauses.join(' AND ')}
      ORDER BY created_at DESC;
    `;

    const result = await this.pool.query(query, values);
    return result.rows as NotificationRecord[];
  }

  /**
   * Marks a single notification as read, scoped to its owner. Returns null
   * when no row matches `id` AND `user_id` together — this covers a
   * nonexistent/deleted id and "exists but belongs to someone else"
   * identically, so callers never learn which case occurred (no existence
   * leak across users).
   *
   * Idempotent: the WHERE clause doesn't require `is_read = false`, so a
   * repeat call still matches and still succeeds; `read_at` is preserved via
   * COALESCE rather than bumped on every call.
   */
  async markAsRead(id: string, userId: string): Promise<NotificationRecord | null> {
    const result = await this.pool.query(
      `
      UPDATE notifications
      SET is_read = TRUE, read_at = COALESCE(read_at, NOW())
      WHERE id = $1 AND user_id = $2
      RETURNING ${NotificationsRepository.PROJECTION};
      `,
      [id, userId]
    );

    return (result.rows[0] as NotificationRecord | undefined) ?? null;
  }

  /**
   * Marks every currently-unread notification for `userId` as read.
   * Idempotent: a repeat call simply matches zero rows and returns 0.
   */
  async markAllAsRead(userId: string): Promise<number> {
    const result = await this.pool.query(
      `
      UPDATE notifications
      SET is_read = TRUE, read_at = COALESCE(read_at, NOW())
      WHERE user_id = $1 AND is_read = FALSE
      RETURNING id;
      `,
      [userId]
    );

    return result.rowCount ?? 0;
  }

  async getUnreadCount(userId: string): Promise<number> {
    const result = await this.pool.query<{ count: string }>(
      `
      SELECT COUNT(*)::text AS count
      FROM notifications
      WHERE user_id = $1 AND is_read = FALSE;
      `,
      [userId]
    );

    return Number(result.rows[0]?.count ?? '0');
  }

  async markAsSent(id: string): Promise<void> {
    await this.pool.query(
      `
      UPDATE notifications
      SET status = 'sent', sent_at = NOW(), retry_count = 0, last_error = NULL
      WHERE id = $1;
      `,
      [id]
    );
  }

  async markAsFailed(id: string, error: string | null): Promise<void> {
    await this.pool.query(
      `
      UPDATE notifications
      SET status = 'failed', retry_count = retry_count + 1, last_error = $2
      WHERE id = $1;
      `,
      [id, error]
    );
  }

  async recordDeliveryLog(notificationId: string, attempt: number, status: string, error: string | null): Promise<void> {
    await this.pool.query(
      `
      INSERT INTO notification_delivery_log(notification_id, attempt, status, error)
      VALUES ($1, $2, $3, $4);
      `,
      [notificationId, attempt, status, error]
    );
  }

  async listPushTokens(): Promise<string[]> {
    const result = await this.pool.query<{ user_id: string }>(
      `SELECT DISTINCT user_id FROM user_push_tokens WHERE is_active = TRUE;`,
    );
    return result.rows.map((row) => row.user_id);
  }

  async getPushTokensForUser(userId: string): Promise<string[]> {
    const result = await this.pool.query<{ token: string }>(
      `
      SELECT token
      FROM user_push_tokens
      WHERE user_id = $1 AND is_active = TRUE
      ORDER BY updated_at DESC;
      `,
      [userId],
    );
    return result.rows.map((row) => row.token);
  }
}
