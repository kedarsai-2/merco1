import { Injectable } from '@nestjs/common';
import { Inject } from '@nestjs/common';
import { Pool } from 'pg';
import { PG_POOL } from '../database/database.constants';

export type CommentRecord = {
  id: string;
  articleId: string;
  authorId: string;
  body: string;
  status: string;
  createdAt: string;
  updatedAt: string;
};

export type CreateCommentPayload = {
  articleId: string;
  authorId: string;
  body: string;
};

@Injectable()
export class CommentsRepository {
  constructor(@Inject(PG_POOL) private readonly pool: Pool) {}

  async initSchema(): Promise<void> {
    // Schema is managed via migrations/001_create_articles_schema.sql
  }

  async articleExists(articleId: string): Promise<boolean> {
    const result = await this.pool.query(
      `SELECT 1 FROM articles WHERE id = $1 LIMIT 1;`,
      [articleId]
    );
    return (result.rowCount ?? 0) > 0;
  }

  async create(payload: CreateCommentPayload): Promise<CommentRecord> {
    const result = await this.pool.query(
      `
      INSERT INTO comments(article_id, user_id, content, status)
      VALUES ($1, $2, $3, 'pending')
      RETURNING
        id,
        article_id AS "articleId",
        user_id AS "authorId",
        content AS body,
        status,
        created_at AS "createdAt",
        updated_at AS "updatedAt";
      `,
      [payload.articleId, payload.authorId, payload.body]
    );
    return result.rows[0] as CommentRecord;
  }

  async findByArticle(
    articleId: string,
    limit: number = 50,
    offset: number = 0
  ): Promise<{ comments: CommentRecord[]; total: number }> {
    const countResult = await this.pool.query(
      `SELECT COUNT(*) AS count FROM comments WHERE article_id = $1 AND status IN ('approved', 'pending');`,
      [articleId]
    );
    const total = parseInt(countResult.rows[0].count, 10);

    const result = await this.pool.query(
      `
      SELECT
        id,
        article_id AS "articleId",
        user_id AS "authorId",
        content AS body,
        status,
        created_at AS "createdAt",
        updated_at AS "updatedAt"
      FROM comments
      WHERE article_id = $1 AND status IN ('approved', 'pending')
      ORDER BY created_at ASC
      LIMIT $2 OFFSET $3;
      `,
      [articleId, limit, offset]
    );

    return { comments: result.rows as CommentRecord[], total };
  }
}
