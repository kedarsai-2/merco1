import { Inject, Injectable } from '@nestjs/common';
import { Pool } from 'pg';
import { PG_POOL } from '../database/database.constants';
import { decodeArticleCursor, encodeArticleCursor } from './article-cursor.util';
import {
  ArticleRecord,
  ArticleStatus,
  CreateArticlePayload,
  CorrectionRecord,
  EditorialLogRecord,
  UpdateArticlePayload,
  TrustData,
  SourceLink,
  VerificationState,
} from './article.types';

/**
 * Excludes soft-deleted articles and guards scheduled ones from reader feeds:
 * articles with a future published_at are hidden even if someone queries by id.
 * Applied to all public-facing queries; admin/editorial queries skip it.
 */
const VISIBILITY_GUARD = `a.deleted_at IS NULL AND (a.published_at IS NULL OR a.published_at <= NOW())`;

const ARTICLE_PROJECTION = `
  a.id, a.title, a.slug, a.excerpt, a.content,
  a.author_id              AS "authorId",
  a.publisher_id           AS "publisherId",
  a.region_id              AS "regionId",
  a.category_id            AS "categoryId",
  a.status, a.breaking, a.featured,
  a.published_at           AS "publishedAt",
  a.scheduled_publish_at   AS "scheduledPublishAt",
  a.assigned_editor_id     AS "assignedEditorId",
  a.rejected_reason        AS "rejectedReason",
  a.changes_requested_reason AS "changesRequestedReason",
  a.correction_count       AS "correctionCount",
  a.created_at             AS "createdAt",
  a.updated_at             AS "updatedAt"`;

@Injectable()
export class ArticlesRepository {
  constructor(@Inject(PG_POOL) private readonly pool: Pool) {}

  async create(payload: CreateArticlePayload, slug: string): Promise<ArticleRecord> {
    const result = await this.pool.query(
      `
      INSERT INTO articles (
        title, slug, excerpt, content, author_id, publisher_id,
        region_id, category_id, breaking, featured
      )
      VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10)
      RETURNING ${ARTICLE_PROJECTION};
      `,
      [
        payload.title,
        slug,
        payload.excerpt ?? null,
        payload.content,
        payload.authorId,
        payload.publisherId,
        payload.regionId,
        payload.categoryId,
        payload.breaking ?? false,
        payload.featured ?? false,
      ]
    );
    return result.rows[0] as ArticleRecord;
  }

  async findById(id: string, likedByUserId?: string): Promise<ArticleRecord | null> {
    const likedExpr = likedByUserId
      ? `(ar.id IS NOT NULL) AS "isLiked"`
      : `false AS "isLiked"`;
    const joinClause = likedByUserId
      ? `LEFT JOIN article_reactions ar ON ar.article_id = a.id AND ar.user_id = $2`
      : '';
    const params: unknown[] = likedByUserId ? [id, likedByUserId] : [id];
    const result = await this.pool.query(
      `SELECT ${ARTICLE_PROJECTION}, ${likedExpr} FROM articles a ${joinClause} WHERE a.id = $1 AND ${VISIBILITY_GUARD};`,
      params
    );
    return (result.rows[0] as ArticleRecord | undefined) ?? null;
  }

  /** findByIdRaw bypasses VISIBILITY_GUARD — for internal editorial operations. */
  async findByIdRaw(id: string): Promise<ArticleRecord | null> {
    const result = await this.pool.query(
      `SELECT ${ARTICLE_PROJECTION} FROM articles a WHERE a.id = $1 AND a.deleted_at IS NULL;`,
      [id]
    );
    return (result.rows[0] as ArticleRecord | undefined) ?? null;
  }

  async list(params: {
    status?: ArticleStatus;
    authorId?: string;
    regionId?: string;
    categoryId?: string;
    categorySlug?: string;
    zodiacSign?: string;
    languages?: string[];
    interests?: string[];
    district?: string;
    cursor?: string;
    limit?: number;
    likedByUserId?: string;
  }): Promise<{ articles: ArticleRecord[]; nextCursor: string | null }> {
    const { status, authorId, regionId, categoryId, categorySlug, zodiacSign, languages, interests, district, likedByUserId } = params;
    const limitVal = params.limit ?? 20;
    const decodedCursor = params.cursor ? decodeArticleCursor(params.cursor) : null;
    const values: unknown[] = [];
    let idx = 1;
    const push = (value: unknown): number => { values.push(value); return idx++; };
    const where: string[] = [VISIBILITY_GUARD];

    const needsRegionJoin = Boolean(languages?.length) || Boolean(district);
    const needsCategoryJoin = Boolean(interests?.length) || Boolean(categorySlug);

    if (status) where.push(`a.status = $${push(status)}`);
    if (authorId) where.push(`a.author_id = $${push(authorId)}`);
    if (regionId) where.push(`a.region_id = $${push(regionId)}`);
    if (categoryId) where.push(`a.category_id = $${push(categoryId)}`);
    if (categorySlug) where.push(`c.slug = $${push(categorySlug)}`);
    if (zodiacSign) where.push(`a.zodiac_sign = $${push(zodiacSign)}`);
    if (languages?.length) where.push(`r.language_code = ANY($${push(languages)})`);
    if (district) where.push(`r.city ILIKE $${push(district)}`);
    if (interests?.length) where.push(`c.slug = ANY($${push(interests)})`);
    if (decodedCursor) {
      const createdAtIdx = push(decodedCursor.createdAt);
      const idIdx = push(decodedCursor.id);
      where.push(`(a.created_at < $${createdAtIdx} OR (a.created_at = $${createdAtIdx} AND a.id < $${idIdx}))`);
    }

    const likedJoinClause = likedByUserId
      ? `LEFT JOIN article_reactions ar ON ar.article_id = a.id AND ar.user_id = $${push(likedByUserId)}`
      : '';
    const likedExpr = likedByUserId ? `(ar.id IS NOT NULL) AS "isLiked"` : `false AS "isLiked"`;

    const limitIdx = push(limitVal + 1);
    const query = `
      SELECT ${ARTICLE_PROJECTION}, ${likedExpr}
      FROM articles a
      ${needsRegionJoin ? 'JOIN regions r ON r.id = a.region_id' : ''}
      ${needsCategoryJoin ? 'JOIN categories c ON c.id = a.category_id' : ''}
      ${likedJoinClause}
      WHERE ${where.join(' AND ')}
      ORDER BY a.created_at DESC, a.id DESC
      LIMIT $${limitIdx};
    `;

    const result = await this.pool.query(query, values);
    const rows = result.rows as ArticleRecord[];
    const hasMore = rows.length > limitVal;
    const articles = hasMore ? rows.slice(0, limitVal) : rows;
    const last = articles[articles.length - 1];
    const nextCursor =
      hasMore && last ? encodeArticleCursor({ v: 1, createdAt: last.createdAt, id: last.id }) : null;
    return { articles, nextCursor };
  }

  async update(id: string, payload: UpdateArticlePayload): Promise<ArticleRecord | null> {
    const updates: string[] = [];
    const values: unknown[] = [];
    let index = 1;

    if (payload.title !== undefined) { updates.push(`title = $${index++}`); values.push(payload.title); }
    if (payload.excerpt !== undefined) { updates.push(`excerpt = $${index++}`); values.push(payload.excerpt); }
    if (payload.content !== undefined) { updates.push(`content = $${index++}`); values.push(payload.content); }
    if (payload.regionId !== undefined) { updates.push(`region_id = $${index++}`); values.push(payload.regionId); }
    if (payload.categoryId !== undefined) { updates.push(`category_id = $${index++}`); values.push(payload.categoryId); }
    if (payload.breaking !== undefined) { updates.push(`breaking = $${index++}`); values.push(payload.breaking); }
    if (payload.featured !== undefined) { updates.push(`featured = $${index++}`); values.push(payload.featured); }

    if (updates.length === 0) return this.findByIdRaw(id);

    updates.push('updated_at = NOW()');
    values.push(id);

    const result = await this.pool.query(
      `UPDATE articles SET ${updates.join(', ')} WHERE id = $${index} RETURNING ${ARTICLE_PROJECTION};`,
      values
    );
    return (result.rows[0] as ArticleRecord | undefined) ?? null;
  }

  /** Direct publish — used by the scheduler and direct editor action. */
  async publish(id: string): Promise<ArticleRecord | null> {
    const result = await this.pool.query(
      `
      UPDATE articles
      SET status = 'published', published_at = NOW(), updated_at = NOW(),
          scheduled_publish_at = NULL
      WHERE id = $1 AND deleted_at IS NULL
      RETURNING ${ARTICLE_PROJECTION};
      `,
      [id]
    );
    return (result.rows[0] as ArticleRecord | undefined) ?? null;
  }

  async submitForReview(id: string): Promise<ArticleRecord | null> {
    const result = await this.pool.query(
      `
      UPDATE articles
      SET status = 'pending_review', updated_at = NOW()
      WHERE id = $1 AND status IN ('draft', 'changes_requested', 'unpublished') AND deleted_at IS NULL
      RETURNING ${ARTICLE_PROJECTION};
      `,
      [id]
    );
    return (result.rows[0] as ArticleRecord | undefined) ?? null;
  }

  /** Approve: either immediately publishes or schedules. */
  async approve(
    id: string,
    scheduledPublishAt: Date | null
  ): Promise<ArticleRecord | null> {
    const willSchedule = scheduledPublishAt && scheduledPublishAt > new Date();
    if (willSchedule) {
      const result = await this.pool.query(
        `
        UPDATE articles
        SET status = 'scheduled', scheduled_publish_at = $2, updated_at = NOW()
        WHERE id = $1 AND status = 'pending_review' AND deleted_at IS NULL
        RETURNING ${ARTICLE_PROJECTION};
        `,
        [id, scheduledPublishAt]
      );
      return (result.rows[0] as ArticleRecord | undefined) ?? null;
    }

    const result = await this.pool.query(
      `
      UPDATE articles
      SET status = 'published', published_at = NOW(), updated_at = NOW(),
          scheduled_publish_at = NULL
      WHERE id = $1 AND status = 'pending_review' AND deleted_at IS NULL
      RETURNING ${ARTICLE_PROJECTION};
      `,
      [id]
    );
    return (result.rows[0] as ArticleRecord | undefined) ?? null;
  }

  async reject(id: string, reason: string): Promise<ArticleRecord | null> {
    const result = await this.pool.query(
      `
      UPDATE articles
      SET status = 'rejected', rejected_reason = $2, updated_at = NOW()
      WHERE id = $1 AND status = 'pending_review' AND deleted_at IS NULL
      RETURNING ${ARTICLE_PROJECTION};
      `,
      [id, reason]
    );
    return (result.rows[0] as ArticleRecord | undefined) ?? null;
  }

  async requestChanges(id: string, reason: string): Promise<ArticleRecord | null> {
    const result = await this.pool.query(
      `
      UPDATE articles
      SET status = 'changes_requested', changes_requested_reason = $2, updated_at = NOW()
      WHERE id = $1 AND status = 'pending_review' AND deleted_at IS NULL
      RETURNING ${ARTICLE_PROJECTION};
      `,
      [id, reason]
    );
    return (result.rows[0] as ArticleRecord | undefined) ?? null;
  }

  async unpublish(id: string): Promise<ArticleRecord | null> {
    const result = await this.pool.query(
      `
      UPDATE articles
      SET status = 'unpublished', updated_at = NOW()
      WHERE id = $1 AND status = 'published' AND deleted_at IS NULL
      RETURNING ${ARTICLE_PROJECTION};
      `,
      [id]
    );
    return (result.rows[0] as ArticleRecord | undefined) ?? null;
  }

  async archive(id: string): Promise<ArticleRecord | null> {
    const result = await this.pool.query(
      `
      UPDATE articles
      SET status = 'archived', updated_at = NOW()
      WHERE id = $1 AND status IN ('published', 'unpublished') AND deleted_at IS NULL
      RETURNING ${ARTICLE_PROJECTION};
      `,
      [id]
    );
    return (result.rows[0] as ArticleRecord | undefined) ?? null;
  }

  async assignEditor(id: string, editorId: string): Promise<ArticleRecord | null> {
    const result = await this.pool.query(
      `
      UPDATE articles
      SET assigned_editor_id = $2, updated_at = NOW()
      WHERE id = $1 AND deleted_at IS NULL
      RETURNING ${ARTICLE_PROJECTION};
      `,
      [id, editorId]
    );
    return (result.rows[0] as ArticleRecord | undefined) ?? null;
  }

  async setBreaking(id: string, breaking: boolean): Promise<ArticleRecord | null> {
    const result = await this.pool.query(
      `
      UPDATE articles
      SET breaking = $2, updated_at = NOW()
      WHERE id = $1 AND status = 'published' AND deleted_at IS NULL
      RETURNING ${ARTICLE_PROJECTION};
      `,
      [id, breaking]
    );
    return (result.rows[0] as ArticleRecord | undefined) ?? null;
  }

  /** Applies a correction in-place and captures the old content as a snapshot. */
  async addCorrection(
    id: string,
    editorId: string,
    summary: string,
    correctionType: string,
    updates: { title?: string; excerpt?: string; content?: string }
  ): Promise<{ article: ArticleRecord; correction: CorrectionRecord } | null> {
    const client = await this.pool.connect();
    try {
      await client.query('BEGIN');

      const existing = await client.query(
        `SELECT id, title, excerpt, content FROM articles WHERE id = $1 AND status = 'published' AND deleted_at IS NULL FOR UPDATE;`,
        [id]
      );
      if (existing.rows.length === 0) {
        await client.query('ROLLBACK');
        return null;
      }
      const old = existing.rows[0] as { id: string; title: string; excerpt: string | null; content: string };

      // Build article update
      const articleCols: string[] = ['correction_count = correction_count + 1', 'updated_at = NOW()'];
      const articleVals: unknown[] = [id];
      let ai = 2;
      if (updates.title) { articleCols.push(`title = $${ai++}`); articleVals.push(updates.title); }
      if (updates.excerpt !== undefined) { articleCols.push(`excerpt = $${ai++}`); articleVals.push(updates.excerpt); }
      if (updates.content) { articleCols.push(`content = $${ai++}`); articleVals.push(updates.content); }

      const articleResult = await client.query(
        `UPDATE articles SET ${articleCols.join(', ')} WHERE id = $1 RETURNING ${ARTICLE_PROJECTION};`,
        articleVals
      );

      // Save snapshot of old content
      const corrResult = await client.query(
        `
        INSERT INTO article_correction_history
          (article_id, editor_id, summary, correction_type, previous_title, previous_excerpt, previous_content)
        VALUES ($1, $2, $3, $4, $5, $6, $7)
        RETURNING
          id, article_id AS "articleId", editor_id AS "editorId",
          summary, correction_type AS "correctionType",
          previous_title AS "previousTitle", previous_excerpt AS "previousExcerpt",
          previous_content AS "previousContent", corrected_at AS "correctedAt";
        `,
        [id, editorId, summary, correctionType, old.title, old.excerpt ?? null, old.content]
      );

      await client.query('COMMIT');
      return {
        article: articleResult.rows[0] as ArticleRecord,
        correction: corrResult.rows[0] as CorrectionRecord,
      };
    } catch (err) {
      await client.query('ROLLBACK');
      throw err;
    } finally {
      client.release();
    }
  }

  async logEditorialAction(entry: {
    articleId: string;
    actorId: string;
    action: string;
    fromStatus?: string | null;
    toStatus?: string | null;
    reason?: string | null;
    metadata?: Record<string, unknown>;
  }): Promise<EditorialLogRecord> {
    const result = await this.pool.query(
      `
      INSERT INTO article_editorial_log
        (article_id, actor_id, action, from_status, to_status, reason, metadata)
      VALUES ($1, $2, $3, $4, $5, $6, $7)
      RETURNING
        id, article_id AS "articleId", actor_id AS "actorId",
        action, from_status AS "fromStatus", to_status AS "toStatus",
        reason, metadata, created_at AS "createdAt";
      `,
      [
        entry.articleId,
        entry.actorId,
        entry.action,
        entry.fromStatus ?? null,
        entry.toStatus ?? null,
        entry.reason ?? null,
        JSON.stringify(entry.metadata ?? {}),
      ]
    );
    return result.rows[0] as EditorialLogRecord;
  }

  async getEditorialLog(articleId: string): Promise<EditorialLogRecord[]> {
    const result = await this.pool.query(
      `
      SELECT
        id, article_id AS "articleId", actor_id AS "actorId",
        action, from_status AS "fromStatus", to_status AS "toStatus",
        reason, metadata, created_at AS "createdAt"
      FROM article_editorial_log
      WHERE article_id = $1
      ORDER BY created_at DESC;
      `,
      [articleId]
    );
    return result.rows as EditorialLogRecord[];
  }

  async getCorrectionHistory(articleId: string): Promise<CorrectionRecord[]> {
    const result = await this.pool.query(
      `
      SELECT
        id, article_id AS "articleId", editor_id AS "editorId",
        summary, correction_type AS "correctionType",
        previous_title AS "previousTitle", previous_excerpt AS "previousExcerpt",
        previous_content AS "previousContent", corrected_at AS "correctedAt"
      FROM article_correction_history
      WHERE article_id = $1
      ORDER BY corrected_at DESC;
      `,
      [articleId]
    );
    return result.rows as CorrectionRecord[];
  }

  /** Returns published articles in the same category, excluding the given article. */
  async findRelated(id: string, likedByUserId?: string, limit = 10): Promise<ArticleRecord[]> {
    const likedJoinClause = likedByUserId
      ? `LEFT JOIN article_reactions ar ON ar.article_id = a.id AND ar.user_id = $3`
      : '';
    const likedExpr = likedByUserId ? `(ar.id IS NOT NULL) AS "isLiked"` : `false AS "isLiked"`;
    const params: unknown[] = likedByUserId ? [id, limit, likedByUserId] : [id, limit];

    const result = await this.pool.query(
      `
      SELECT ${ARTICLE_PROJECTION}, ${likedExpr}
      FROM articles a
      ${likedJoinClause}
      WHERE a.category_id = (SELECT category_id FROM articles WHERE id = $1 AND deleted_at IS NULL)
        AND a.id != $1
        AND ${VISIBILITY_GUARD}
        AND a.status = 'published'
      ORDER BY a.published_at DESC
      LIMIT $2;
      `,
      params
    );
    return result.rows as ArticleRecord[];
  }

  // ─── Trust Card ─────────────────────────────────────────────────────────────

  /**
   * Assembles the TrustData for an article: verification state + flags from the
   * articles row, the linked publisher (if any), and all source links.
   * Verification is read as-stored; it is never derived from the presence of a
   * source link or URL.
   */
  async findTrustData(articleId: string): Promise<TrustData> {
    const articleResult = await this.pool.query(
      `
      SELECT
        a.verification_state       AS "verificationState",
        a.is_developing            AS "isDeveloping",
        a.is_sponsored             AS "isSponsored",
        a.sponsor_disclosure       AS "sponsorDisclosure",
        a.correction_count         AS "correctionCount",
        a.verification_changed_at  AS "verificationChangedAt",
        p.id                       AS "publisherId",
        p.name                     AS "publisherName",
        p.logo_url                 AS "publisherLogoUrl",
        p.source_type              AS "publisherSourceType",
        p.website_url              AS "publisherWebsiteUrl"
      FROM articles a
      LEFT JOIN publishers p ON p.id = a.publisher_id AND p.is_active = true
      WHERE a.id = $1 AND a.deleted_at IS NULL;
      `,
      [articleId]
    );

    const row = articleResult.rows[0] as
      | {
          verificationState: string | null;
          isDeveloping: boolean | null;
          isSponsored: boolean | null;
          sponsorDisclosure: string | null;
          correctionCount: number | null;
          verificationChangedAt: string | null;
          publisherId: string | null;
          publisherName: string | null;
          publisherLogoUrl: string | null;
          publisherSourceType: string | null;
          publisherWebsiteUrl: string | null;
        }
      | undefined;

    const sourceLinks = await this.findSourceLinks(articleId);

    return {
      publisher: row?.publisherId
        ? {
            id: row.publisherId,
            name: row.publisherName ?? '',
            logoUrl: row.publisherLogoUrl,
            sourceType: row.publisherSourceType ?? 'UNVERIFIED',
            websiteUrl: row.publisherWebsiteUrl,
          }
        : null,
      verificationState: (row?.verificationState as VerificationState) ?? 'UNVERIFIED',
      isDeveloping: row?.isDeveloping ?? false,
      isSponsored: row?.isSponsored ?? false,
      sponsorDisclosure: row?.sponsorDisclosure ?? null,
      sourceLinks,
      correctionCount: row?.correctionCount ?? 0,
      verificationChangedAt: row?.verificationChangedAt ?? null,
    };
  }

  async findSourceLinks(articleId: string): Promise<SourceLink[]> {
    const result = await this.pool.query(
      `
      SELECT id, url, label, is_primary AS "isPrimary", sort_order AS "sortOrder"
      FROM article_source_links
      WHERE article_id = $1
      ORDER BY is_primary DESC, sort_order ASC, created_at ASC;
      `,
      [articleId]
    );
    return result.rows as SourceLink[];
  }

  async insertSourceLink(
    articleId: string,
    link: { url: string; label?: string | null; isPrimary?: boolean; sortOrder?: number }
  ): Promise<SourceLink> {
    const result = await this.pool.query(
      `
      INSERT INTO article_source_links (article_id, url, label, is_primary, sort_order)
      VALUES ($1, $2, $3, $4, $5)
      RETURNING id, url, label, is_primary AS "isPrimary", sort_order AS "sortOrder";
      `,
      [articleId, link.url, link.label ?? null, link.isPrimary ?? false, link.sortOrder ?? 0]
    );
    return result.rows[0] as SourceLink;
  }

  async deleteSourceLink(id: string, articleId: string): Promise<boolean> {
    const result = await this.pool.query(
      `DELETE FROM article_source_links WHERE id = $1 AND article_id = $2;`,
      [id, articleId]
    );
    return (result.rowCount ?? 0) > 0;
  }

  /**
   * Atomically updates verification_state and writes an immutable audit row.
   * Returns the new state, or null if the article does not exist.
   */
  async updateVerificationState(
    articleId: string,
    state: VerificationState,
    changedById: string,
    reason?: string | null
  ): Promise<TrustData | null> {
    const client = await this.pool.connect();
    try {
      await client.query('BEGIN');

      const current = await client.query(
        `SELECT verification_state FROM articles WHERE id = $1 AND deleted_at IS NULL FOR UPDATE;`,
        [articleId]
      );
      if (current.rows.length === 0) {
        await client.query('ROLLBACK');
        return null;
      }
      const fromState = (current.rows[0] as { verification_state: string }).verification_state;

      await client.query(
        `
        UPDATE articles
        SET verification_state = $2,
            verification_changed_by = $3,
            verification_changed_at = NOW(),
            updated_at = NOW()
        WHERE id = $1;
        `,
        [articleId, state, changedById]
      );

      await client.query(
        `
        INSERT INTO article_verification_audit (article_id, changed_by, from_state, to_state, reason)
        VALUES ($1, $2, $3, $4, $5);
        `,
        [articleId, changedById, fromState, state, reason ?? null]
      );

      await client.query('COMMIT');
    } catch (err) {
      await client.query('ROLLBACK');
      throw err;
    } finally {
      client.release();
    }

    return this.findTrustData(articleId);
  }

  // ─── Local Impact ───────────────────────────────────────────────────────────

  /**
   * Returns active (non-expired) impacts for readers. Excludes EXPIRED status
   * and rows whose expires_at has passed. Editorial callers pass includeExpired.
   */
  async findLocalImpacts(
    articleId: string,
    opts: { includeExpired?: boolean } = {}
  ): Promise<import('./article.types').LocalImpact[]> {
    const where = opts.includeExpired
      ? `li.article_id = $1`
      : `li.article_id = $1 AND li.status <> 'EXPIRED' AND (li.expires_at IS NULL OR li.expires_at > NOW())`;

    const result = await this.pool.query(
      `
      SELECT
        li.id,
        li.impact_type            AS "impactType",
        li.status,
        li.title,
        li.who_is_affected        AS "whoIsAffected",
        li.effective_at           AS "effectiveAt",
        li.deadline_at            AS "deadlineAt",
        li.expires_at             AS "expiresAt",
        li.official_url           AS "officialUrl",
        li.official_phone         AS "officialPhone",
        li.official_contact_name  AS "officialContactName",
        li.verified_at            AS "verifiedAt"
      FROM local_impacts li
      WHERE ${where}
      ORDER BY li.deadline_at ASC NULLS LAST, li.created_at DESC;
      `,
      [articleId]
    );

    const impacts = result.rows as Array<
      Omit<import('./article.types').LocalImpact, 'locations'>
    >;
    if (impacts.length === 0) return [];

    const ids = impacts.map((i) => i.id);
    const locResult = await this.pool.query(
      `
      SELECT
        impact_id      AS "impactId",
        state_id       AS "stateId",
        district_id    AS "districtId",
        mandal_id      AS "mandalId",
        locality_id    AS "localityId",
        location_label AS "locationLabel"
      FROM local_impact_locations
      WHERE impact_id = ANY($1)
      ORDER BY sort_order ASC;
      `,
      [ids]
    );

    const byImpact = new Map<string, import('./article.types').ImpactLocation[]>();
    for (const loc of locResult.rows as Array<
      import('./article.types').ImpactLocation & { impactId: string }
    >) {
      const { impactId, ...rest } = loc;
      if (!byImpact.has(impactId)) byImpact.set(impactId, []);
      byImpact.get(impactId)!.push({ ...rest, locationLabel: rest.locationLabel ?? '' });
    }

    return impacts.map((i) => ({ ...i, locations: byImpact.get(i.id) ?? [] }));
  }

  /** Returns articles due for scheduled publication. Called by the scheduler. */
  async findDueScheduledArticles(): Promise<ArticleRecord[]> {
    const result = await this.pool.query(
      `
      SELECT ${ARTICLE_PROJECTION}
      FROM articles a
      WHERE a.status = 'scheduled'
        AND a.scheduled_publish_at <= NOW()
        AND a.deleted_at IS NULL
      ORDER BY a.scheduled_publish_at ASC
      LIMIT 100;
      `
    );
    return result.rows as ArticleRecord[];
  }
}
