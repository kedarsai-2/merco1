import { Inject, Injectable } from '@nestjs/common';
import { Pool } from 'pg';
import { PG_POOL } from '../database/database.constants';

export type MandalRecord = {
  id: string;
  name: string;
  nameTe: string | null;
  nameHi: string | null;
  districtId: string;
  stateProvince: string | null;
};

@Injectable()
export class MandalsRepository {
  constructor(@Inject(PG_POOL) private readonly pool: Pool) {}

  async listByDistrict(districtId: string): Promise<MandalRecord[]> {
    const result = await this.pool.query(
      `
      SELECT
        id, name,
        name_te AS "nameTe",
        name_hi AS "nameHi",
        district_id AS "districtId",
        state_province AS "stateProvince"
      FROM mandals
      WHERE is_active = TRUE AND district_id = $1
      ORDER BY name ASC;
      `,
      [districtId]
    );
    return result.rows as MandalRecord[];
  }
}
