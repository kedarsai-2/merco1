import { Inject, Injectable } from '@nestjs/common';
import { Pool } from 'pg';
import { PG_POOL } from '../database/database.constants';
import { AssignmentRecord, AssignmentStatus } from './assignments.types';

@Injectable()
export class AssignmentsRepository {
  constructor(@Inject(PG_POOL) private readonly pool: Pool) {}

  async create(payload: {
    reporterId: string;
    createdBy: string;
    title: string;
    brief: string;
    location: string;
    priority: string;
    dueAt: string | null;
  }): Promise<AssignmentRecord> {
    const result = await this.pool.query(
      `
      INSERT INTO assignments (
        reporter_id, created_by, title, brief, location, priority, due_at
      )
      VALUES ($1, $2, $3, $4, $5, $6, $7)
      RETURNING
        id,
        reporter_id AS "reporterId",
        created_by AS "createdBy",
        title,
        brief,
        location,
        priority,
        status,
        due_at AS "dueAt",
        created_at AS "createdAt",
        updated_at AS "updatedAt";
      `,
      [
        payload.reporterId,
        payload.createdBy,
        payload.title,
        payload.brief,
        payload.location,
        payload.priority,
        payload.dueAt,
      ]
    );
    return result.rows[0] as AssignmentRecord;
  }

  async listForReporter(reporterId: string, limit = 50): Promise<AssignmentRecord[]> {
    const result = await this.pool.query(
      `
      SELECT
        id,
        reporter_id AS "reporterId",
        created_by AS "createdBy",
        title,
        brief,
        location,
        priority,
        status,
        due_at AS "dueAt",
        created_at AS "createdAt",
        updated_at AS "updatedAt"
      FROM assignments
      WHERE reporter_id = $1
      ORDER BY due_at NULLS LAST, created_at DESC
      LIMIT $2;
      `,
      [reporterId, limit]
    );
    return result.rows as AssignmentRecord[];
  }

  async listAll(limit = 100): Promise<AssignmentRecord[]> {
    const result = await this.pool.query(
      `
      SELECT
        id,
        reporter_id AS "reporterId",
        created_by AS "createdBy",
        title,
        brief,
        location,
        priority,
        status,
        due_at AS "dueAt",
        created_at AS "createdAt",
        updated_at AS "updatedAt"
      FROM assignments
      ORDER BY created_at DESC
      LIMIT $1;
      `,
      [limit]
    );
    return result.rows as AssignmentRecord[];
  }

  async findById(id: string): Promise<AssignmentRecord | null> {
    const result = await this.pool.query(
      `
      SELECT
        id,
        reporter_id AS "reporterId",
        created_by AS "createdBy",
        title,
        brief,
        location,
        priority,
        status,
        due_at AS "dueAt",
        created_at AS "createdAt",
        updated_at AS "updatedAt"
      FROM assignments
      WHERE id = $1;
      `,
      [id]
    );
    return (result.rows[0] as AssignmentRecord | undefined) ?? null;
  }

  async updateStatus(
    id: string,
    reporterId: string,
    status: AssignmentStatus
  ): Promise<AssignmentRecord | null> {
    const result = await this.pool.query(
      `
      UPDATE assignments
      SET status = $3, updated_at = NOW()
      WHERE id = $1 AND reporter_id = $2
      RETURNING
        id,
        reporter_id AS "reporterId",
        created_by AS "createdBy",
        title,
        brief,
        location,
        priority,
        status,
        due_at AS "dueAt",
        created_at AS "createdAt",
        updated_at AS "updatedAt";
      `,
      [id, reporterId, status]
    );
    return (result.rows[0] as AssignmentRecord | undefined) ?? null;
  }
}
