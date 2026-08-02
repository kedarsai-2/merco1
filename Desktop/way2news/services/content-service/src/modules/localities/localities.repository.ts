import { Inject, Injectable } from '@nestjs/common';
import { Pool } from 'pg';
import { PG_POOL } from '../database/database.constants';

export type LocalityRecord = {
  id: string;
  name: string;
  nameTe: string | null;
  nameHi: string | null;
  mandalId: string;
  districtId: string;
};

@Injectable()
export class LocalitiesRepository {
  constructor(@Inject(PG_POOL) private readonly pool: Pool) {}

  async listByMandal(mandalId: string): Promise<LocalityRecord[]> {
    const result = await this.pool.query(
      `
      SELECT
        id, name,
        name_te AS "nameTe",
        name_hi AS "nameHi",
        mandal_id AS "mandalId",
        district_id AS "districtId"
      FROM localities
      WHERE is_active = TRUE AND mandal_id = $1
      ORDER BY name ASC;
      `,
      [mandalId]
    );
    return result.rows as LocalityRecord[];
  }
}
