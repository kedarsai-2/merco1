import { Inject, Injectable } from '@nestjs/common';
import { Pool } from 'pg';
import { PG_POOL } from '../database/database.constants';

export type JobRecord = {
  id: string;
  title: string;
  organization: string;
  description: string | null;
  category: string | null;
  stateId: string | null;
  qualification: string | null;
  totalPosts: number | null;
  applyStartDate: string | null;
  applyEndDate: string;
  notificationDate: string | null;
  resultDate: string | null;
  officialUrl: string;
  sourceName: string | null;
};

export type ListJobsParams = {
  category?: string;
  stateId?: string;
  page: number;
  pageSize: number;
};

@Injectable()
export class JobsRepository {
  constructor(@Inject(PG_POOL) private readonly pool: Pool) {}

  async list(params: ListJobsParams): Promise<JobRecord[]> {
    const values: unknown[] = [];
    let idx = 1;
    const push = (value: unknown): number => {
      values.push(value);
      return idx++;
    };

    // Only live listings: active and not past their application deadline.
    const where: string[] = [`is_active = TRUE`, `apply_end_date >= CURRENT_DATE`];
    if (params.category) where.push(`category = $${push(params.category)}`);
    if (params.stateId) where.push(`state_id = $${push(params.stateId)}`);

    const limitIdx = push(params.pageSize);
    const offsetIdx = push((params.page - 1) * params.pageSize);

    const result = await this.pool.query(
      `
      SELECT
        id, title, organization, description, category,
        state_id AS "stateId",
        qualification,
        total_posts AS "totalPosts",
        apply_start_date AS "applyStartDate",
        apply_end_date AS "applyEndDate",
        notification_date AS "notificationDate",
        result_date AS "resultDate",
        official_url AS "officialUrl",
        source_name AS "sourceName"
      FROM jobs
      WHERE ${where.join(' AND ')}
      ORDER BY apply_end_date ASC, created_at DESC
      LIMIT $${limitIdx} OFFSET $${offsetIdx};
      `,
      values
    );
    return result.rows as JobRecord[];
  }

  async findById(id: string): Promise<JobRecord | null> {
    const result = await this.pool.query(
      `
      SELECT
        id, title, organization, description, category,
        state_id AS "stateId",
        qualification,
        total_posts AS "totalPosts",
        apply_start_date AS "applyStartDate",
        apply_end_date AS "applyEndDate",
        notification_date AS "notificationDate",
        result_date AS "resultDate",
        official_url AS "officialUrl",
        source_name AS "sourceName"
      FROM jobs
      WHERE id = $1 AND is_active = TRUE;
      `,
      [id]
    );
    return (result.rows[0] as JobRecord | undefined) ?? null;
  }
}
