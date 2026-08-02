import { Inject, Injectable } from '@nestjs/common';
import { Pool } from 'pg';
import { PG_POOL } from '../database/database.constants';

export type MagazineEdition = {
  id: string;
  magazineSlug: string;
  title: string;
  editionDate: string;
  coverImageUrl: string | null;
  summary: string | null;
  language: string;
};

export type MagazineArticle = {
  articleId: string;
  title: string;
  excerpt: string | null;
  pageNumber: number;
  sortOrder: number;
};

export type MagazineEditionWithArticles = MagazineEdition & {
  articles: MagazineArticle[];
};

@Injectable()
export class MagazinesRepository {
  constructor(@Inject(PG_POOL) private readonly pool: Pool) {}

  /** Latest published edition per magazine slug — the "shelf". */
  async listShelf(): Promise<MagazineEdition[]> {
    const result = await this.pool.query(`
      SELECT DISTINCT ON (magazine_slug)
        id,
        magazine_slug AS "magazineSlug",
        title,
        edition_date AS "editionDate",
        cover_image_url AS "coverImageUrl",
        summary, language
      FROM magazine_editions
      WHERE is_published = TRUE
      ORDER BY magazine_slug, edition_date DESC;
    `);
    return result.rows as MagazineEdition[];
  }

  async listEditions(slug: string): Promise<MagazineEdition[]> {
    const result = await this.pool.query(
      `
      SELECT
        id,
        magazine_slug AS "magazineSlug",
        title,
        edition_date AS "editionDate",
        cover_image_url AS "coverImageUrl",
        summary, language
      FROM magazine_editions
      WHERE is_published = TRUE AND magazine_slug = $1
      ORDER BY edition_date DESC;
      `,
      [slug]
    );
    return result.rows as MagazineEdition[];
  }

  async getEdition(
    slug: string,
    editionId: string
  ): Promise<MagazineEditionWithArticles | null> {
    const editionResult = await this.pool.query(
      `
      SELECT
        id,
        magazine_slug AS "magazineSlug",
        title,
        edition_date AS "editionDate",
        cover_image_url AS "coverImageUrl",
        summary, language
      FROM magazine_editions
      WHERE is_published = TRUE AND magazine_slug = $1 AND id = $2;
      `,
      [slug, editionId]
    );
    const edition = editionResult.rows[0] as MagazineEdition | undefined;
    if (!edition) return null;

    const articlesResult = await this.pool.query(
      `
      SELECT
        a.id AS "articleId",
        a.title,
        a.excerpt,
        ma.page_number AS "pageNumber",
        ma.sort_order AS "sortOrder"
      FROM magazine_articles ma
      JOIN articles a ON a.id = ma.article_id
      WHERE ma.edition_id = $1
        AND a.status = 'published'
        AND a.deleted_at IS NULL
      ORDER BY ma.sort_order ASC, ma.page_number ASC;
      `,
      [editionId]
    );

    return {
      ...edition,
      articles: articlesResult.rows as MagazineArticle[],
    };
  }
}
