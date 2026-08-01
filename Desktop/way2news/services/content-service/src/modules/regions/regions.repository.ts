import { Inject, Injectable } from '@nestjs/common';
import { Pool } from 'pg';
import { PG_POOL } from '../database/database.constants';

export type DistrictRecord = {
  id: string;
  name: string;
  city: string | null;
  state: string | null;
  languageCode: string;
};

export type StateRecord = {
  id: string;
  name: string;
};

/** Deterministic, URL-safe id for a state derived from its display name — there's no separate `states` table. */
function slugifyState(name: string): string {
  return name
    .trim()
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/(^-|-$)/g, '');
}

@Injectable()
export class RegionsRepository {
  constructor(@Inject(PG_POOL) private readonly pool: Pool) {}

  /**
   * Real, DB-backed district list — a "district" is a `regions` row.
   * articles.region_id is a UUID FK into this table, so callers need the
   * actual ids to filter feeds/articles by district (a hardcoded numeric
   * stub, as this used to be, can never match a real article).
   */
  async listDistricts(): Promise<DistrictRecord[]> {
    const result = await this.pool.query(`
      SELECT
        id, name, city,
        state_province AS "state",
        language_code AS "languageCode"
      FROM regions
      WHERE active = TRUE
      ORDER BY state_province ASC NULLS LAST, city ASC NULLS LAST, name ASC;
    `);
    return result.rows as DistrictRecord[];
  }

  async listStates(): Promise<StateRecord[]> {
    const result = await this.pool.query(`
      SELECT DISTINCT state_province
      FROM regions
      WHERE active = TRUE AND state_province IS NOT NULL
      ORDER BY state_province ASC;
    `);
    return (result.rows as { state_province: string }[]).map((row) => ({
      id: slugifyState(row.state_province),
      name: row.state_province
    }));
  }
}
