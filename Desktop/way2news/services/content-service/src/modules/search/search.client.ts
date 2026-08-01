import { Inject, Injectable, Logger } from '@nestjs/common';
import { Pool } from 'pg';
import { PG_POOL } from '../database/database.constants';

export const OPEN_SEARCH_CLIENT = Symbol('OPEN_SEARCH_CLIENT');

export interface OpenSearchClient {
  indexArticle(article: Record<string, unknown>): Promise<void>;
  searchArticles(params: { query: string; regionId?: string; limit: number; cursor?: string; likedByUserId?: string }): Promise<{ articles: Record<string, unknown>[]; nextCursor: string | null }>;
  searchSuggestions(query: string, limit: number): Promise<string[]>;
}

@Injectable()
export class PostgresSearchClient implements OpenSearchClient {
  private readonly logger = new Logger(PostgresSearchClient.name);

  constructor(@Inject(PG_POOL) private readonly pool: Pool) {}

  async indexArticle(_article: Record<string, unknown>): Promise<void> {
    // Articles are indexed via Postgres tsvector in SearchRepository.upsertArticleIndex
    this.logger.debug('PostgresSearchClient: article indexing handled by repository');
  }

  async searchArticles(params: { query: string; regionId?: string; limit: number; cursor?: string; likedByUserId?: string }): Promise<{ articles: Record<string, unknown>[]; nextCursor: string | null }> {
    const searchQuery = params.query.trim().replace(/[^a-zA-Z0-9\s]/g, '');
    if (!searchQuery) {
      return { articles: [], nextCursor: null };
    }

    const limitVal = (params.limit ?? 20) + 1;
    const paramsList: unknown[] = [searchQuery];

    let idx = 2;
    let regionFilter = '';
    if (params.regionId) {
      regionFilter = `AND a.region_id = $${idx++}`;
      paramsList.push(params.regionId);
    }

    let cursorFilter = '';
    if (params.cursor) {
      cursorFilter = `AND a.created_at < $${idx++}`;
      paramsList.push(params.cursor);
    }

    let likedJoin = '';
    let likedExpr = 'false AS "isLiked"';
    if (params.likedByUserId) {
      likedJoin = `LEFT JOIN article_reactions ar ON ar.article_id = a.id AND ar.user_id = $${idx++}`;
      likedExpr = '(ar.id IS NOT NULL) AS "isLiked"';
      paramsList.push(params.likedByUserId);
    }

    const result = await this.pool.query(
      `
      SELECT
        a.id, a.title, a.slug, a.excerpt, a.content,
        a.author_id AS "authorId",
        a.publisher_id AS "publisherId",
        a.region_id AS "regionId",
        a.category_id AS "categoryId",
        a.status, a.breaking, a.featured,
        a.published_at AS "publishedAt",
        a.created_at AS "createdAt",
        a.updated_at AS "updatedAt",
        ${likedExpr},
        ts_rank(s.title_tsv, plainto_tsquery('english', $1)) +
        ts_rank(s.content_tsv, plainto_tsquery('english', $1)) AS rank
      FROM articles a
      JOIN article_search_index s ON s.article_id = a.id
      ${likedJoin}
      WHERE a.status = 'published'
        AND (s.title_tsv @@ plainto_tsquery('english', $1)
          OR s.content_tsv @@ plainto_tsquery('english', $1))
        ${regionFilter}
        ${cursorFilter}
      ORDER BY rank DESC, a.created_at DESC
      LIMIT $${idx};
      `,
      [...paramsList, limitVal]
    );

    const rows = result.rows as Record<string, unknown>[];
    const hasMore = rows.length > limitVal - 1;
    const articles = hasMore ? rows.slice(0, limitVal - 1) : rows;
    const nextCursor = hasMore && articles.length > 0 ? String((articles[articles.length - 1] as Record<string, unknown>).createdAt) : null;

    this.logger.debug(`PostgresSearchClient: found ${articles.length} results for query "${params.query}"`);
    return { articles, nextCursor };
  }

  async searchSuggestions(query: string, limit: number): Promise<string[]> {
    if (!query.trim()) return [];

    const result = await this.pool.query(
      `
      SELECT DISTINCT a.title
      FROM articles a
      JOIN article_search_index s ON s.article_id = a.id
      WHERE a.status = 'published'
        AND s.title_tsv @@ plainto_tsquery('english', $1)
      ORDER BY ts_rank(s.title_tsv, plainto_tsquery('english', $1)) DESC
      LIMIT $2;
      `,
      [query, limit]
    );

    return result.rows.map((r: Record<string, unknown>) => r.title as string);
  }
}

@Injectable()
export class NoopOpenSearchClient implements OpenSearchClient {
  private readonly logger = new Logger(NoopOpenSearchClient.name);

  async indexArticle(_article: Record<string, unknown>): Promise<void> {
    this.logger.debug('OpenSearch indexArticle stub — no provider configured');
  }

  async searchArticles(_params: { query: string; regionId?: string; limit: number; cursor?: string; likedByUserId?: string }): Promise<{ articles: Record<string, unknown>[]; nextCursor: string | null }> {
    this.logger.debug('OpenSearch searchArticles stub — no provider configured');
    return { articles: [], nextCursor: null };
  }

  async searchSuggestions(_query: string, _limit: number): Promise<string[]> {
    this.logger.debug('OpenSearch searchSuggestions stub — no provider configured');
    return [];
  }
}
