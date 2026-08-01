import { Injectable } from '@nestjs/common';
import { Inject } from '@nestjs/common';
import { Pool } from 'pg';
import { PG_POOL } from '../database/database.constants';

export type BookmarkRecord = {
  id: string;
  userId: string;
  articleId: string;
  createdAt: string;
};

@Injectable()
export class BookmarksRepository {
  constructor(@Inject(PG_POOL) private readonly pool: Pool) {}

  async initSchema(): Promise<void> {
    // Schema is managed via migrations/003_create_user_bookmarks.sql
  }

  async addBookmark(userId: string, articleId: string): Promise<BookmarkRecord> {
    const result = await this.pool.query(
      `
      INSERT INTO user_bookmarks(user_id, article_id)
      VALUES ($1, $2)
      ON CONFLICT (user_id, article_id) DO UPDATE SET created_at = NOW()
      RETURNING id, user_id AS "userId", article_id AS "articleId", created_at AS "createdAt";
      `,
      [userId, articleId]
    );
    return result.rows[0] as BookmarkRecord;
  }

  async removeBookmark(userId: string, articleId: string): Promise<boolean> {
    const result = await this.pool.query(
      `
      DELETE FROM user_bookmarks
      WHERE user_id = $1 AND article_id = $2
      RETURNING id;
      `,
      [userId, articleId]
    );
    return (result.rowCount ?? 0) > 0;
  }

  async getBookmarks(
    userId: string,
    limit: number = 50,
    offset: number = 0
  ): Promise<{ bookmarks: BookmarkRecord[]; total: number }> {
    const countResult = await this.pool.query(
      `SELECT COUNT(*) AS count FROM user_bookmarks WHERE user_id = $1;`,
      [userId]
    );
    const total = parseInt(countResult.rows[0].count, 10);

    const result = await this.pool.query(
      `
      SELECT id, user_id AS "userId", article_id AS "articleId", created_at AS "createdAt"
      FROM user_bookmarks
      WHERE user_id = $1
      ORDER BY created_at DESC
      LIMIT $2 OFFSET $3;
      `,
      [userId, limit, offset]
    );

    return {
      bookmarks: result.rows as BookmarkRecord[],
      total,
    };
  }

  async isBookmarked(userId: string, articleId: string): Promise<boolean> {
    const result = await this.pool.query(
      `SELECT 1 FROM user_bookmarks WHERE user_id = $1 AND article_id = $2 LIMIT 1;`,
      [userId, articleId]
    );
    return (result.rowCount ?? 0) > 0;
  }

  async syncBookmarks(userId: string, articleIds: string[]): Promise<BookmarkRecord[]> {
    if (articleIds.length === 0) return [];
    const result = await this.pool.query(
      `
      SELECT id, user_id AS "userId", article_id AS "articleId", created_at AS "createdAt"
      FROM user_bookmarks
      WHERE user_id = $1 AND article_id = ANY($2::uuid[])
      ORDER BY created_at DESC;
      `,
      [userId, articleIds]
    );
    return result.rows as BookmarkRecord[];
  }
}
