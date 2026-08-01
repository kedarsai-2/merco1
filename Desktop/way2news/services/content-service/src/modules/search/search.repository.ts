import { Injectable, OnModuleInit } from '@nestjs/common';
import { Inject } from '@nestjs/common';
import { Pool } from 'pg';
import { PG_POOL } from '../database/database.constants';
import { OpenSearchClient, OPEN_SEARCH_CLIENT } from './search.client';

@Injectable()
export class SearchRepository implements OnModuleInit {
  constructor(
    @Inject(PG_POOL) private readonly pool: Pool,
    @Inject(OPEN_SEARCH_CLIENT) private readonly openSearchClient: OpenSearchClient
  ) {}

  async onModuleInit(): Promise<void> {
    await this.initSchema();
  }

  async initSchema(): Promise<void> {
    await this.pool.query('CREATE EXTENSION IF NOT EXISTS pgcrypto;');
    await this.pool.query(`
      CREATE TABLE IF NOT EXISTS article_search_index (
        article_id UUID PRIMARY KEY REFERENCES articles(id) ON DELETE CASCADE,
        title_tsv TSVECTOR NOT NULL,
        content_tsv TSVECTOR NOT NULL,
        indexed_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
      );
    `);

    await this.pool.query(`
      CREATE INDEX IF NOT EXISTS idx_article_search_title
      ON article_search_index USING GIN (title_tsv);
    `);

    await this.pool.query(`
      CREATE INDEX IF NOT EXISTS idx_article_search_content
      ON article_search_index USING GIN (content_tsv);
    `);
  }

  async upsertArticleIndex(articleId: string, title: string, content: string): Promise<void> {
    await this.pool.query(
      `
      INSERT INTO article_search_index(article_id, title_tsv, content_tsv)
      VALUES ($1, to_tsvector('english', $2), to_tsvector('english', $3))
      ON CONFLICT (article_id) DO UPDATE
      SET title_tsv = EXCLUDED.title_tsv,
          content_tsv = EXCLUDED.content_tsv,
          indexed_at = NOW();
      `,
      [articleId, title, content]
    );

    await this.openSearchClient.indexArticle({ articleId, title, content });
  }

  async removeArticleIndex(articleId: string): Promise<void> {
    await this.pool.query(
      `DELETE FROM article_search_index WHERE article_id = $1;`,
      [articleId]
    );
  }
}
