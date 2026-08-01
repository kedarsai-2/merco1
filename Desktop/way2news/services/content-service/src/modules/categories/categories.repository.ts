import { Inject, Injectable } from '@nestjs/common';
import { Pool } from 'pg';
import { PG_POOL } from '../database/database.constants';

export type CategoryRecord = {
  id: string;
  name: string;
  slug: string;
  parentId: string | null;
  sortOrder: number;
};

@Injectable()
export class CategoriesRepository {
  constructor(@Inject(PG_POOL) private readonly pool: Pool) {}

  /**
   * Real, DB-backed category list — articles.category_id is a UUID FK into
   * this table, so callers need the actual ids to filter feeds/articles by
   * category (a hardcoded "1".."6" stub, as this used to be, can never
   * match a real article).
   */
  async list(): Promise<CategoryRecord[]> {
    const result = await this.pool.query(`
      SELECT
        id, name, slug,
        parent_id AS "parentId",
        sort_order AS "sortOrder"
      FROM categories
      WHERE active = TRUE
      ORDER BY sort_order ASC, name ASC;
    `);
    return result.rows as CategoryRecord[];
  }
}
