import { Inject, Injectable } from '@nestjs/common';
import { Pool } from 'pg';
import { PG_POOL } from '../database/database.constants';
import {
  CreatePublisherPayload,
  PublisherRecord,
  UpdatePublisherPayload,
} from './publisher.types';

const PROJECTION = `
  id, name,
  logo_url    AS "logoUrl",
  source_type AS "sourceType",
  website_url AS "websiteUrl",
  description,
  is_active   AS "isActive",
  created_at  AS "createdAt",
  updated_at  AS "updatedAt"`;

@Injectable()
export class PublishersRepository {
  constructor(@Inject(PG_POOL) private readonly pool: Pool) {}

  async list(): Promise<PublisherRecord[]> {
    const result = await this.pool.query(
      `SELECT ${PROJECTION} FROM publishers ORDER BY name ASC;`
    );
    return result.rows as PublisherRecord[];
  }

  async findById(id: string): Promise<PublisherRecord | null> {
    const result = await this.pool.query(
      `SELECT ${PROJECTION} FROM publishers WHERE id = $1;`,
      [id]
    );
    return (result.rows[0] as PublisherRecord | undefined) ?? null;
  }

  async create(payload: CreatePublisherPayload): Promise<PublisherRecord> {
    const result = await this.pool.query(
      `
      INSERT INTO publishers (name, logo_url, source_type, website_url, description)
      VALUES ($1, $2, $3, $4, $5)
      RETURNING ${PROJECTION};
      `,
      [
        payload.name,
        payload.logoUrl ?? null,
        payload.sourceType ?? 'UNVERIFIED',
        payload.websiteUrl ?? null,
        payload.description ?? null,
      ]
    );
    return result.rows[0] as PublisherRecord;
  }

  async update(id: string, payload: UpdatePublisherPayload): Promise<PublisherRecord | null> {
    const updates: string[] = [];
    const values: unknown[] = [];
    let idx = 1;
    const set = (col: string, val: unknown) => {
      updates.push(`${col} = $${idx++}`);
      values.push(val);
    };

    if (payload.name !== undefined) set('name', payload.name);
    if (payload.logoUrl !== undefined) set('logo_url', payload.logoUrl);
    if (payload.sourceType !== undefined) set('source_type', payload.sourceType);
    if (payload.websiteUrl !== undefined) set('website_url', payload.websiteUrl);
    if (payload.description !== undefined) set('description', payload.description);
    if (payload.isActive !== undefined) set('is_active', payload.isActive);

    if (updates.length === 0) return this.findById(id);

    updates.push('updated_at = NOW()');
    values.push(id);

    const result = await this.pool.query(
      `UPDATE publishers SET ${updates.join(', ')} WHERE id = $${idx} RETURNING ${PROJECTION};`,
      values
    );
    return (result.rows[0] as PublisherRecord | undefined) ?? null;
  }
}
