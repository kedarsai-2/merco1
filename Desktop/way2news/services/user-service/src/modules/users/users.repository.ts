import { Injectable } from '@nestjs/common';
import { Inject } from '@nestjs/common';
import { Pool } from 'pg';
import { PG_POOL } from '../database/database.constants';
import { UserRecord } from './users.types';

export type CreateUserPayload = {
  email: string;
  name: string;
  interests?: string[];
  preferredLanguages?: string[];
  district?: string;
  state?: string;
  roles?: string[];
};

@Injectable()
export class UsersRepository {
  constructor(@Inject(PG_POOL) private readonly pool: Pool) {}

  async initSchema(): Promise<void> {
    await this.pool.query('CREATE EXTENSION IF NOT EXISTS pgcrypto;');
    await this.pool.query(`
      CREATE TABLE IF NOT EXISTS users (
        id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
        email VARCHAR(255) UNIQUE NOT NULL,
        name VARCHAR(255) NOT NULL,
        interests TEXT[] DEFAULT '{}',
        preferred_languages TEXT[] DEFAULT '{}',
        district VARCHAR(120),
        state VARCHAR(120),
        roles TEXT[] DEFAULT '{user}',
        created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
        updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
      );
    `);

    // Keep the dev auto-migrate path in sync with ALTER-based migrations
    // (007 location, 009 mandal/locality, 010 suppressed categories).
    await this.pool.query(
      `ALTER TABLE users ADD COLUMN IF NOT EXISTS suppressed_category_slugs JSONB NOT NULL DEFAULT '[]';`
    );

    await this.pool.query(`
      CREATE TABLE IF NOT EXISTS article_reads (
        id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
        user_id UUID NOT NULL,
        article_id UUID NOT NULL,
        read_duration_seconds INT NOT NULL,
        created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
      );
    `);

    await this.pool.query(`
      CREATE INDEX IF NOT EXISTS idx_users_email
      ON users(email);
    `);

    await this.pool.query(`
      CREATE INDEX IF NOT EXISTS idx_article_reads_user
      ON article_reads(user_id, created_at DESC);
    `);
  }

  async create(payload: CreateUserPayload): Promise<UserRecord> {
    const result = await this.pool.query(
      `
      INSERT INTO users(email, name, interests, preferred_languages, district, state, roles)
      VALUES ($1, $2, $3, $4, $5, $6, $7)
      RETURNING
        id, email, name,
        interests, preferred_languages AS "preferredLanguages",
        district, state,
        COALESCE(suppressed_category_slugs, '[]'::jsonb) AS "suppressedCategorySlugs",
        roles,
        created_at AS "createdAt",
        updated_at AS "updatedAt";
      `,
      [
        payload.email.toLowerCase(),
        payload.name,
        payload.interests ?? [],
        payload.preferredLanguages ?? [],
        payload.district ?? null,
        payload.state ?? null,
        payload.roles ?? ['user']
      ]
    );

    return result.rows[0] as UserRecord;
  }

  async findByEmail(email: string): Promise<UserRecord | null> {
    const result = await this.pool.query(
      `
      SELECT
        id, email, name,
        interests, preferred_languages AS "preferredLanguages",
        district, state,
        COALESCE(suppressed_category_slugs, '[]'::jsonb) AS "suppressedCategorySlugs",
        roles,
        created_at AS "createdAt",
        updated_at AS "updatedAt"
      FROM users
      WHERE email = $1;
      `,
      [email.toLowerCase()]
    );

    return (result.rows[0] as UserRecord | undefined) ?? null;
  }

  async findById(id: string): Promise<UserRecord | null> {
    const result = await this.pool.query(
      `
      SELECT
        id, email, name,
        interests, preferred_languages AS "preferredLanguages",
        district, state,
        COALESCE(suppressed_category_slugs, '[]'::jsonb) AS "suppressedCategorySlugs",
        roles,
        created_at AS "createdAt",
        updated_at AS "updatedAt"
      FROM users
      WHERE id = $1;
      `,
      [id]
    );

    return (result.rows[0] as UserRecord | undefined) ?? null;
  }

  async updatePreferences(
    id: string,
    payload: { interests?: string[]; preferredLanguages?: string[]; district?: string; state?: string; mandalId?: string; localityId?: string; suppressedCategorySlugs?: string[] }
  ): Promise<UserRecord> {
    const sets: string[] = [];
    const values: unknown[] = [];
    let idx = 1;

    if (payload.interests !== undefined) {
      sets.push(`interests = $${idx++}`);
      values.push(payload.interests);
    }
    if (payload.preferredLanguages !== undefined) {
      sets.push(`preferred_languages = $${idx++}`);
      values.push(payload.preferredLanguages);
    }
    if (payload.district !== undefined) {
      sets.push(`district = $${idx++}`);
      values.push(payload.district);
    }
    if (payload.state !== undefined) {
      sets.push(`state = $${idx++}`);
      values.push(payload.state);
    }
    if (payload.mandalId !== undefined) {
      sets.push(`mandal_id = $${idx++}`);
      values.push(payload.mandalId);
    }
    if (payload.localityId !== undefined) {
      sets.push(`locality_id = $${idx++}`);
      values.push(payload.localityId);
    }
    if (payload.suppressedCategorySlugs !== undefined) {
      // Stored as JSONB; the service has already merged/capped the list.
      sets.push(`suppressed_category_slugs = $${idx++}::jsonb`);
      values.push(JSON.stringify(payload.suppressedCategorySlugs));
    }

    sets.push(`updated_at = NOW()`);
    values.push(id);

    const result = await this.pool.query(
      `
      UPDATE users
      SET ${sets.join(', ')}
      WHERE id = $${idx}
      RETURNING
        id, email, name,
        interests, preferred_languages AS "preferredLanguages",
        district, state,
        COALESCE(suppressed_category_slugs, '[]'::jsonb) AS "suppressedCategorySlugs",
        roles,
        created_at AS "createdAt",
        updated_at AS "updatedAt";
      `,
      values
    );

    return result.rows[0] as UserRecord;
  }

  // Idempotent single-topic add — reuses the existing `interests` array
  // rather than a separate "followed topics" table, so it stays the same
  // list that feed personalization already reads.
  async followTopic(userId: string, slug: string): Promise<UserRecord> {
    const result = await this.pool.query(
      `
      UPDATE users
      SET interests = ARRAY(SELECT DISTINCT unnest(interests || ARRAY[$2::text])), updated_at = NOW()
      WHERE id = $1
      RETURNING
        id, email, name,
        interests, preferred_languages AS "preferredLanguages",
        district, state,
        COALESCE(suppressed_category_slugs, '[]'::jsonb) AS "suppressedCategorySlugs",
        roles,
        created_at AS "createdAt",
        updated_at AS "updatedAt";
      `,
      [userId, slug]
    );
    return result.rows[0] as UserRecord;
  }

  async unfollowTopic(userId: string, slug: string): Promise<UserRecord> {
    const result = await this.pool.query(
      `
      UPDATE users
      SET interests = array_remove(interests, $2), updated_at = NOW()
      WHERE id = $1
      RETURNING
        id, email, name,
        interests, preferred_languages AS "preferredLanguages",
        district, state,
        COALESCE(suppressed_category_slugs, '[]'::jsonb) AS "suppressedCategorySlugs",
        roles,
        created_at AS "createdAt",
        updated_at AS "updatedAt";
      `,
      [userId, slug]
    );
    return result.rows[0] as UserRecord;
  }

  async getReadHistory(userId: string, limit: number, offset: number): Promise<{ id: string; articleId: string; readDurationSeconds: number; createdAt: string }[]> {
    const result = await this.pool.query(
      `
      SELECT
        id,
        article_id AS "articleId",
        read_duration_seconds AS "readDurationSeconds",
        created_at AS "createdAt"
      FROM article_reads
      WHERE user_id = $1
      ORDER BY created_at DESC
      LIMIT $2 OFFSET $3;
      `,
      [userId, limit, offset]
    );

    return result.rows;
  }

  async recordRead(userId: string, articleId: string, readDurationSeconds: number): Promise<void> {
    await this.pool.query(
      `
      INSERT INTO article_reads(user_id, article_id, read_duration_seconds)
      VALUES ($1, $2, $3);
      `,
      [userId, articleId, readDurationSeconds]
    );
  }

  async updateRoles(id: string, roles: string[]): Promise<UserRecord> {
    const result = await this.pool.query(
      `
      UPDATE users
      SET roles = $1, updated_at = NOW()
      WHERE id = $2
      RETURNING
        id, email, name,
        interests, preferred_languages AS "preferredLanguages",
        district, state,
        COALESCE(suppressed_category_slugs, '[]'::jsonb) AS "suppressedCategorySlugs",
        roles,
        created_at AS "createdAt",
        updated_at AS "updatedAt";
      `,
      [roles, id]
    );
    return result.rows[0] as UserRecord;
  }
}
