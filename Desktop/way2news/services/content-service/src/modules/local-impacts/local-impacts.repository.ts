import { Inject, Injectable } from '@nestjs/common';
import { Pool } from 'pg';
import { PG_POOL } from '../database/database.constants';
import { ImpactLocation, LocalImpact } from '../articles/article.types';

export type CreateImpactInput = {
  articleId: string;
  impactType: string;
  status?: string;
  title: string;
  whoIsAffected?: string | null;
  effectiveAt?: string | null;
  deadlineAt?: string | null;
  expiresAt?: string | null;
  officialUrl?: string | null;
  officialPhone?: string | null;
  officialContactName?: string | null;
  createdBy: string;
  locations?: ImpactLocation[];
};

export type UpdateImpactInput = Partial<Omit<CreateImpactInput, 'articleId' | 'createdBy'>> & {
  updatedBy: string;
};

const IMPACT_PROJECTION = `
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
  li.verified_at            AS "verifiedAt",
  li.article_id             AS "articleId",
  li.created_by             AS "createdBy"`;

@Injectable()
export class LocalImpactsRepository {
  constructor(@Inject(PG_POOL) private readonly pool: Pool) {}

  /**
   * Reader-facing list: excludes EXPIRED status and rows whose expires_at has
   * passed. Never returns actor UUIDs.
   */
  async findLocalImpactsPublic(articleId: string): Promise<LocalImpact[]> {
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
      WHERE li.article_id = $1
        AND li.status <> 'EXPIRED'
        AND (li.expires_at IS NULL OR li.expires_at > NOW())
      ORDER BY li.deadline_at ASC NULLS LAST, li.created_at DESC;
      `,
      [articleId]
    );
    const impacts = result.rows as Array<Omit<LocalImpact, 'locations'>>;
    const withLocations = await Promise.all(
      impacts.map(async (i) => ({ ...i, locations: await this.findLocations(i.id) }))
    );
    return withLocations;
  }

  async findRawById(
    impactId: string
  ): Promise<(LocalImpact & { articleId: string; createdBy: string }) | null> {
    const result = await this.pool.query(
      `SELECT ${IMPACT_PROJECTION} FROM local_impacts li WHERE li.id = $1;`,
      [impactId]
    );
    const impact = result.rows[0] as (LocalImpact & { articleId: string; createdBy: string }) | undefined;
    if (!impact) return null;
    impact.locations = await this.findLocations(impactId);
    return impact;
  }

  private async findLocations(impactId: string): Promise<ImpactLocation[]> {
    const result = await this.pool.query(
      `
      SELECT
        state_id       AS "stateId",
        district_id    AS "districtId",
        mandal_id      AS "mandalId",
        locality_id    AS "localityId",
        location_label AS "locationLabel"
      FROM local_impact_locations
      WHERE impact_id = $1
      ORDER BY sort_order ASC;
      `,
      [impactId]
    );
    return (result.rows as ImpactLocation[]).map((r) => ({ ...r, locationLabel: r.locationLabel ?? '' }));
  }

  async create(input: CreateImpactInput): Promise<LocalImpact> {
    const client = await this.pool.connect();
    try {
      await client.query('BEGIN');
      const result = await client.query(
        `
        INSERT INTO local_impacts (
          article_id, impact_type, status, title, who_is_affected,
          effective_at, deadline_at, expires_at,
          official_url, official_phone, official_contact_name, created_by
        )
        VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12)
        RETURNING id;
        `,
        [
          input.articleId,
          input.impactType,
          input.status ?? 'ANNOUNCED',
          input.title,
          input.whoIsAffected ?? null,
          input.effectiveAt ?? null,
          input.deadlineAt ?? null,
          input.expiresAt ?? null,
          input.officialUrl ?? null,
          input.officialPhone ?? null,
          input.officialContactName ?? null,
          input.createdBy,
        ]
      );
      const impactId = (result.rows[0] as { id: string }).id;
      await this.insertLocations(client, impactId, input.locations ?? []);
      await client.query('COMMIT');
      const created = await this.findRawById(impactId);
      return created!;
    } catch (err) {
      await client.query('ROLLBACK');
      throw err;
    } finally {
      client.release();
    }
  }

  async update(impactId: string, input: UpdateImpactInput): Promise<LocalImpact | null> {
    const client = await this.pool.connect();
    try {
      await client.query('BEGIN');
      const updates: string[] = [];
      const values: unknown[] = [];
      let idx = 1;
      const set = (col: string, val: unknown) => {
        updates.push(`${col} = $${idx++}`);
        values.push(val);
      };

      if (input.impactType !== undefined) set('impact_type', input.impactType);
      if (input.status !== undefined) set('status', input.status);
      if (input.title !== undefined) set('title', input.title);
      if (input.whoIsAffected !== undefined) set('who_is_affected', input.whoIsAffected);
      if (input.effectiveAt !== undefined) set('effective_at', input.effectiveAt);
      if (input.deadlineAt !== undefined) set('deadline_at', input.deadlineAt);
      if (input.expiresAt !== undefined) set('expires_at', input.expiresAt);
      if (input.officialUrl !== undefined) set('official_url', input.officialUrl);
      if (input.officialPhone !== undefined) set('official_phone', input.officialPhone);
      if (input.officialContactName !== undefined) set('official_contact_name', input.officialContactName);
      set('updated_by', input.updatedBy);
      // Re-verify on any editorial edit.
      updates.push('verified_at = NOW()');
      updates.push('updated_at = NOW()');
      values.push(impactId);

      const result = await client.query(
        `UPDATE local_impacts SET ${updates.join(', ')} WHERE id = $${idx} RETURNING id;`,
        values
      );
      if (result.rows.length === 0) {
        await client.query('ROLLBACK');
        return null;
      }

      if (input.locations !== undefined) {
        await client.query(`DELETE FROM local_impact_locations WHERE impact_id = $1;`, [impactId]);
        await this.insertLocations(client, impactId, input.locations);
      }

      await client.query('COMMIT');
      return this.findRawById(impactId);
    } catch (err) {
      await client.query('ROLLBACK');
      throw err;
    } finally {
      client.release();
    }
  }

  async delete(impactId: string): Promise<boolean> {
    const result = await this.pool.query(`DELETE FROM local_impacts WHERE id = $1;`, [impactId]);
    return (result.rowCount ?? 0) > 0;
  }

  private async insertLocations(
    client: { query: (sql: string, params: unknown[]) => Promise<unknown> },
    impactId: string,
    locations: ImpactLocation[]
  ): Promise<void> {
    for (let i = 0; i < locations.length; i++) {
      const loc = locations[i];
      await client.query(
        `
        INSERT INTO local_impact_locations
          (impact_id, state_id, district_id, mandal_id, locality_id, location_label, sort_order)
        VALUES ($1,$2,$3,$4,$5,$6,$7);
        `,
        [
          impactId,
          loc.stateId ?? null,
          loc.districtId ?? null,
          loc.mandalId ?? null,
          loc.localityId ?? null,
          loc.locationLabel ?? null,
          i,
        ]
      );
    }
  }
}
