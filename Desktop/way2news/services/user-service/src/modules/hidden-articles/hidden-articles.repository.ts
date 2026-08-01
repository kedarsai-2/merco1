import { Inject, Injectable } from '@nestjs/common';
import { Pool } from 'pg';
import { PG_POOL } from '../database/database.constants';

export type HiddenArticleRecord = {
  id: string;
  userId: string;
  articleId: string;
  reason: string | null;
  createdAt: string;
};

@Injectable()
export class HiddenArticlesRepository {
  constructor(@Inject(PG_POOL) private readonly pool: Pool) {}

  async hide(userId: string, articleId: string, reason?: string): Promise<HiddenArticleRecord> {
    const result = await this.pool.query(
      `
      INSERT INTO hidden_articles(user_id, article_id, reason)
      VALUES ($1, $2, $3)
      ON CONFLICT (user_id, article_id) DO UPDATE SET reason = EXCLUDED.reason
      RETURNING id, user_id AS "userId", article_id AS "articleId", reason, created_at AS "createdAt";
      `,
      [userId, articleId, reason ?? null]
    );
    return result.rows[0] as HiddenArticleRecord;
  }

  async unhide(userId: string, articleId: string): Promise<boolean> {
    const result = await this.pool.query(
      `
      DELETE FROM hidden_articles
      WHERE user_id = $1 AND article_id = $2
      RETURNING id;
      `,
      [userId, articleId]
    );
    return (result.rowCount ?? 0) > 0;
  }

  async list(userId: string, limit: number, offset: number): Promise<HiddenArticleRecord[]> {
    const result = await this.pool.query(
      `
      SELECT id, user_id AS "userId", article_id AS "articleId", reason, created_at AS "createdAt"
      FROM hidden_articles
      WHERE user_id = $1
      ORDER BY created_at DESC
      LIMIT $2 OFFSET $3;
      `,
      [userId, limit, offset]
    );
    return result.rows as HiddenArticleRecord[];
  }
}
