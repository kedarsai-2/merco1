import { Inject, Injectable } from '@nestjs/common';
import { Pool } from 'pg';
import { PG_POOL } from '../database/database.constants';

@Injectable()
export class ReactionsRepository {
  constructor(@Inject(PG_POOL) private readonly pool: Pool) {}

  /**
   * Idempotent: liking an already-liked article is a no-op — the counter
   * only moves on an actual new reaction (ON CONFLICT DO NOTHING + RETURNING
   * tells us whether a row was really inserted).
   */
  async like(userId: string, articleId: string): Promise<{ liked: boolean }> {
    const inserted = await this.pool.query(
      `
      INSERT INTO article_reactions(user_id, article_id)
      VALUES ($1, $2)
      ON CONFLICT (user_id, article_id) DO NOTHING
      RETURNING id;
      `,
      [userId, articleId]
    );

    if ((inserted.rowCount ?? 0) > 0) {
      await this.pool.query(`UPDATE articles SET likes_count = likes_count + 1 WHERE id = $1;`, [articleId]);
    }

    return { liked: true };
  }

  async unlike(userId: string, articleId: string): Promise<{ liked: boolean }> {
    const deleted = await this.pool.query(
      `
      DELETE FROM article_reactions
      WHERE user_id = $1 AND article_id = $2
      RETURNING id;
      `,
      [userId, articleId]
    );

    if ((deleted.rowCount ?? 0) > 0) {
      await this.pool.query(
        `UPDATE articles SET likes_count = GREATEST(0, likes_count - 1) WHERE id = $1;`,
        [articleId]
      );
    }

    return { liked: false };
  }

  async isLiked(userId: string, articleId: string): Promise<boolean> {
    const result = await this.pool.query(
      `SELECT 1 FROM article_reactions WHERE user_id = $1 AND article_id = $2 LIMIT 1;`,
      [userId, articleId]
    );
    return (result.rowCount ?? 0) > 0;
  }
}
