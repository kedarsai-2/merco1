import { Inject, Injectable } from '@nestjs/common';
import { Pool } from 'pg';
import { PG_POOL } from '../database/database.constants';
import { decodeFeedCursor, encodeFeedCursor } from './feed-cursor.util';
import { FeedType } from './dto/get-feed-query.dto';
import { FeedArticle, FeedPage, FeedReason, RecordReadPayload } from './feed.types';
import { computeFeedReason, FeedReasonParams } from './feed-reason.util';

/** Row shape returned by the scored CTE — includes signals needed for feed-reason computation. */
type ScoredRow = FeedArticle & { score: number; mandalId: string | null; localityId: string | null };

/** Recency-decayed relevance score shared by every ranked feed query. `$N` is the frozen "as of" timestamp param. */
function scoreExpression(asOfParamIndex: number): string {
  return `(
    CASE WHEN a.featured THEN 50 ELSE 0 END +
    CASE WHEN a.breaking THEN 100 ELSE 0 END +
    GREATEST(0, 100 - EXTRACT(EPOCH FROM ($${asOfParamIndex}::timestamptz - COALESCE(a.published_at, a.created_at))) / 3600)
  )::float`;
}

/** Engagement-ranked score for /feed/trending — recency-decayed views/likes/comments. */
function trendingScoreExpression(asOfParamIndex: number): string {
  return `(
    (COALESCE(a.views_count, 0) * 1 + COALESCE(a.likes_count, 0) * 5 + COALESCE(a.comments_count, 0) * 8)
    / POWER(1 + EXTRACT(EPOCH FROM ($${asOfParamIndex}::timestamptz - COALESCE(a.published_at, a.created_at))) / 3600, 1.5)
  )::float`;
}

/** Pure recency score for /feed/breaking — freshest breaking article first. */
function breakingScoreExpression(): string {
  return `EXTRACT(EPOCH FROM COALESCE(a.published_at, a.created_at))::float`;
}

@Injectable()
export class FeedRepository {
  constructor(@Inject(PG_POOL) private readonly pool: Pool) {}

  async initSchema(): Promise<void> {
    await this.pool.query('CREATE EXTENSION IF NOT EXISTS pgcrypto;');
    // Legacy table from before read-tracking was consolidated onto
    // user-service's `article_reads` — kept (unused) rather than dropped to
    // avoid a destructive migration; see feed.repository.recordRead.
    await this.pool.query(`
      CREATE TABLE IF NOT EXISTS feed_reads (
        id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
        user_id UUID NOT NULL,
        article_id UUID NOT NULL,
        read_duration_seconds INTEGER NOT NULL,
        created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
      );
    `);

    await this.pool.query(`
      CREATE INDEX IF NOT EXISTS idx_feed_reads_user_created
      ON feed_reads(user_id, created_at DESC);
    `);
  }

  async getFeed(params: {
    userId?: string;
    feedType: FeedType;
    regionId?: string;
    mandalId?: string;
    localityId?: string;
    categoryId?: string;
    state?: string;
    languages?: string[];
    interests?: string[];
    suppressedInterests?: string[];
    district?: string;
    localityName?: string;
    mandalName?: string;
    cursor?: string;
    limit: number;
  }): Promise<FeedPage> {
    const { userId, feedType, regionId, mandalId, localityId, categoryId, state, languages, interests, suppressedInterests, district, limit } = params;

    const decodedCursor = params.cursor ? decodeFeedCursor(params.cursor) : null;
    const asOf = decodedCursor ? decodedCursor.asOf : new Date().toISOString();

    const values: unknown[] = [];
    let idx = 1;
    const push = (value: unknown): number => {
      values.push(value);
      return idx++;
    };

    const asOfIdx = push(asOf);
    const where: string[] = [
      `a.status = 'published'`,
      `a.deleted_at IS NULL`,
      `a.published_at IS NOT NULL`,
      `a.published_at <= $${asOfIdx}::timestamptz`
    ];

    const needsRegionJoin = Boolean(regionId) || Boolean(languages?.length) || Boolean(district) || Boolean(state) || feedType === 'district' || feedType === 'state';
    const needsCategoryJoin = Boolean(interests?.length) || Boolean(suppressedInterests?.length) || feedType === 'followed';

    if (regionId) where.push(`a.region_id = $${push(regionId)}`);
    if (mandalId) where.push(`a.mandal_id = $${push(mandalId)}`);
    if (localityId) where.push(`a.locality_id = $${push(localityId)}`);
    if (categoryId) where.push(`a.category_id = $${push(categoryId)}`);
    if (languages?.length) where.push(`r.language_code = ANY($${push(languages)})`);
    if (district) where.push(`r.city ILIKE $${push(district)}`);
    if (state) where.push(`r.state_province ILIKE $${push(state)}`);
    if (interests?.length) where.push(`c.slug = ANY($${push(interests)})`);
    // "Show fewer": exclude categories the reader has suppressed. Never overrides
    // breaking/public-importance content (breaking is ranked separately and this
    // personalized feed is not where breaking overrides apply).
    if (suppressedInterests?.length) where.push(`c.slug <> ALL($${push(suppressedInterests)})`);
    if (feedType === 'video') {
      where.push(`EXISTS (
        SELECT 1 FROM media_assets ma
        WHERE ma.article_id = a.id AND ma.type = 'video' AND ma.status = 'ready'
      )`);
    }
    if (userId) {
      where.push(`NOT EXISTS (
        SELECT 1 FROM hidden_articles h
        WHERE h.user_id = $${push(userId)} AND h.article_id = a.id
      )`);
    }

    const likedIdx = userId ? push(userId) : null;
    const likedJoin = likedIdx
      ? `LEFT JOIN article_reactions ar ON ar.article_id = a.id AND ar.user_id = $${likedIdx}`
      : '';
    const likedExpr = likedIdx ? `(ar.id IS NOT NULL) AS "isLiked"` : `false AS "isLiked"`;

    let cursorWhere = '';
    if (decodedCursor) {
      const scoreIdx = push(decodedCursor.score);
      const idIdx = push(decodedCursor.id);
      cursorWhere = `AND (score < $${scoreIdx} OR (score = $${scoreIdx} AND id < $${idIdx}))`;
    }

    const limitIdx = push(limit + 1);

    const query = `
      WITH scored AS (
        SELECT
          a.id, a.title, a.slug, a.excerpt, a.status, a.breaking, a.featured,
          a.region_id AS "regionId",
          a.category_id AS "categoryId",
          a.mandal_id AS "mandalId",
          a.locality_id AS "localityId",
          a.published_at AS "publishedAt",
          a.created_at AS "createdAt",
          a.verification_state AS "verificationState",
          a.is_developing AS "isDeveloping",
          ${likedExpr},
          ${scoreExpression(asOfIdx)} AS score
        FROM articles a
        ${needsRegionJoin ? 'JOIN regions r ON r.id = a.region_id' : ''}
        ${needsCategoryJoin ? 'JOIN categories c ON c.id = a.category_id' : ''}
        ${likedJoin}
        WHERE ${where.join(' AND ')}
      )
      SELECT * FROM scored
      WHERE TRUE ${cursorWhere}
      ORDER BY score DESC, id DESC
      LIMIT $${limitIdx};
    `;

    const result = await this.pool.query(query, values);
    const reasonParams: FeedReasonParams = {
      localityId,
      localityName: params.localityName,
      mandalId,
      mandalName: params.mandalName,
      district,
      state,
      languages,
      interests,
      feedType,
    };
    return this.toPage(result.rows as ScoredRow[], limit, asOf, reasonParams);
  }

  async getTrending(params: { languages?: string[]; cursor?: string; limit: number; userId?: string }): Promise<FeedPage> {
    return this.getRankedPublicFeed({ ...params, scoreExpr: trendingScoreExpression, extraWhere: [] });
  }

  async getBreaking(params: { languages?: string[]; cursor?: string; limit: number; userId?: string }): Promise<FeedPage> {
    return this.getRankedPublicFeed({
      ...params,
      scoreExpr: () => breakingScoreExpression(),
      extraWhere: ['a.breaking = TRUE']
    });
  }

  private async getRankedPublicFeed(params: {
    languages?: string[];
    cursor?: string;
    limit: number;
    scoreExpr: (asOfParamIndex: number) => string;
    extraWhere: string[];
    userId?: string;
  }): Promise<FeedPage> {
    const { languages, limit, scoreExpr, extraWhere, userId } = params;
    const decodedCursor = params.cursor ? decodeFeedCursor(params.cursor) : null;
    const asOf = decodedCursor ? decodedCursor.asOf : new Date().toISOString();

    const values: unknown[] = [];
    let idx = 1;
    const push = (value: unknown): number => {
      values.push(value);
      return idx++;
    };

    const asOfIdx = push(asOf);
    const where: string[] = [
      `a.status = 'published'`,
      `a.deleted_at IS NULL`,
      `a.published_at IS NOT NULL`,
      `a.published_at <= $${asOfIdx}::timestamptz`,
      ...extraWhere
    ];

    const needsRegionJoin = Boolean(languages?.length);
    if (languages?.length) where.push(`r.language_code = ANY($${push(languages)})`);
    if (userId) {
      where.push(`NOT EXISTS (
        SELECT 1 FROM hidden_articles h
        WHERE h.user_id = $${push(userId)} AND h.article_id = a.id
      )`);
    }

    const likedIdx = userId ? push(userId) : null;
    const likedJoin = likedIdx
      ? `LEFT JOIN article_reactions ar ON ar.article_id = a.id AND ar.user_id = $${likedIdx}`
      : '';
    const likedExpr = likedIdx ? `(ar.id IS NOT NULL) AS "isLiked"` : `false AS "isLiked"`;

    let cursorWhere = '';
    if (decodedCursor) {
      const scoreIdx = push(decodedCursor.score);
      const idIdx = push(decodedCursor.id);
      cursorWhere = `AND (score < $${scoreIdx} OR (score = $${scoreIdx} AND id < $${idIdx}))`;
    }

    const limitIdx = push(limit + 1);

    const query = `
      WITH scored AS (
        SELECT
          a.id, a.title, a.slug, a.excerpt, a.status, a.breaking, a.featured,
          a.region_id AS "regionId",
          a.category_id AS "categoryId",
          a.mandal_id AS "mandalId",
          a.locality_id AS "localityId",
          a.published_at AS "publishedAt",
          a.created_at AS "createdAt",
          a.verification_state AS "verificationState",
          a.is_developing AS "isDeveloping",
          ${likedExpr},
          ${scoreExpr(asOfIdx)} AS score
        FROM articles a
        ${needsRegionJoin ? 'JOIN regions r ON r.id = a.region_id' : ''}
        ${likedJoin}
        WHERE ${where.join(' AND ')}
      )
      SELECT * FROM scored
      WHERE TRUE ${cursorWhere}
      ORDER BY score DESC, id DESC
      LIMIT $${limitIdx};
    `;

    const result = await this.pool.query(query, values);
    // No reasonParams → toPage derives BREAKING_NEWS/TRENDING/GENERAL_FEED from
    // the article's own signals (breaking/featured) only.
    return this.toPage(result.rows as ScoredRow[], limit, asOf);
  }

  private toPage(
    rows: ScoredRow[],
    limit: number,
    asOf: string,
    reasonParams?: FeedReasonParams,
  ): FeedPage {
    const hasMore = rows.length > limit;
    const page = hasMore ? rows.slice(0, limit) : rows;
    const last = page[page.length - 1];
    const nextCursor =
      hasMore && last ? encodeFeedCursor({ v: 1, asOf, score: last.score, id: last.id }) : null;

    return {
      articles: page.map(({ score: _score, mandalId, localityId, ...article }) => {
        // mandalId/localityId are internal signals used only to compute the
        // reason — they are stripped from the returned FeedArticle.
        const feedReason: FeedReason = reasonParams
          ? computeFeedReason({ ...article, mandalId, localityId }, reasonParams)
          : computeFeedReason(
              { ...article, mandalId, localityId },
              { feedType: (article.breaking ? 'breaking' : 'trending') },
            );
        return {
          ...article,
          recommendationScore: _score,
          feedReason,
        };
      }),
      nextCursor
    };
  }

  async recordRead(payload: RecordReadPayload): Promise<void> {
    // Canonical read-history store is user-service's `article_reads` table
    // (reachable here via the shared database — same convention already
    // used to join content-service's regions/categories tables above).
    await this.pool.query(
      `
      INSERT INTO article_reads(user_id, article_id, read_duration_seconds)
      VALUES($1, $2, $3);
      `,
      [payload.userId, payload.articleId, payload.readDurationSeconds]
    );
  }
}
