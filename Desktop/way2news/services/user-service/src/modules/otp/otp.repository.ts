import { Injectable } from '@nestjs/common';
import { Inject } from '@nestjs/common';
import { Pool } from 'pg';
import { PG_POOL } from '../database/database.constants';
import { OtpRecord } from './otp.types';

@Injectable()
export class OtpRepository {
  constructor(@Inject(PG_POOL) private readonly pool: Pool) {}

  async initSchema(): Promise<void> {
    await this.pool.query('CREATE EXTENSION IF NOT EXISTS pgcrypto;');
    await this.pool.query(`
      CREATE TABLE IF NOT EXISTS otps (
        id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
        email VARCHAR(255) NOT NULL,
        hashed_otp VARCHAR(255) NOT NULL,
        expires_at TIMESTAMPTZ NOT NULL,
        attempts INT NOT NULL DEFAULT 0,
        max_attempts INT NOT NULL DEFAULT 5,
        created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
      );
    `);

    await this.pool.query(`
      CREATE TABLE IF NOT EXISTS user_sessions (
        id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
        user_id UUID NOT NULL,
        device_name VARCHAR(120),
        refresh_token_hash VARCHAR(255) NOT NULL,
        expires_at TIMESTAMPTZ NOT NULL,
        created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
      );
    `);

    await this.pool.query(`
      CREATE INDEX IF NOT EXISTS idx_otps_email_expires
      ON otps(email, expires_at DESC);
    `);

    await this.pool.query(`
      CREATE INDEX IF NOT EXISTS idx_user_sessions_user
      ON user_sessions(user_id, created_at DESC);
    `);
  }

  async create(email: string, hashedOtp: string, ttlSeconds: number): Promise<OtpRecord> {
    const result = await this.pool.query(
      `
      INSERT INTO otps(email, hashed_otp, expires_at, attempts, max_attempts)
      VALUES ($1, $2, NOW() + INTERVAL '1 second' * $3, 0, 5)
      RETURNING
        id,
        email,
        hashed_otp AS "hashedOtp",
        expires_at AS "expiresAt",
        attempts,
        max_attempts AS "maxAttempts",
        created_at AS "createdAt";
      `,
      [email.toLowerCase(), hashedOtp, ttlSeconds]
    );

    return result.rows[0] as OtpRecord;
  }

  async findLatestByEmail(email: string): Promise<OtpRecord | null> {
    const result = await this.pool.query(
      `
      SELECT
        id, email, hashed_otp AS "hashedOtp",
        expires_at AS "expiresAt", attempts,
        max_attempts AS "maxAttempts", created_at AS "createdAt"
      FROM otps
      WHERE email = $1
      ORDER BY created_at DESC
      LIMIT 1;
      `,
      [email.toLowerCase()]
    );

    return (result.rows[0] as OtpRecord | undefined) ?? null;
  }

  async incrementAttempts(id: string): Promise<void> {
    await this.pool.query(
      `UPDATE otps SET attempts = attempts + 1 WHERE id = $1;`,
      [id]
    );
  }

  async markUsed(email: string): Promise<void> {
    await this.pool.query(
      `DELETE FROM otps WHERE email = $1;`,
      [email.toLowerCase()]
    );
  }

  async createSession(userId: string, refreshTokenHash: string, deviceName: string | null, ttlSeconds: number): Promise<{ id: string }> {
    const result = await this.pool.query(
      `
      INSERT INTO user_sessions(
        user_id,
        device_name,
        refresh_token_hash,
        expires_at,
        refresh_token_expires_at
      )
      VALUES ($1, $2, $3, NOW() + INTERVAL '1 second' * $4, NOW() + INTERVAL '1 second' * $4)
      RETURNING id;
      `,
      [userId, deviceName, refreshTokenHash, ttlSeconds]
    );

    return result.rows[0];
  }

  async findSessionByRefreshTokenHash(hash: string): Promise<{ id: string; userId: string; expiresAt: string } | null> {
    const result = await this.pool.query(
      `
      SELECT id, user_id AS "userId", expires_at AS "expiresAt"
      FROM user_sessions
      WHERE refresh_token_hash = $1 AND expires_at > NOW();
      `,
      [hash]
    );

    const session = result.rows[0] as { id: string; userId: string; expiresAt: string } | undefined;
    return session ?? null;
  }

  async revokeSession(id: string): Promise<void> {
    await this.pool.query(`DELETE FROM user_sessions WHERE id = $1;`, [id]);
  }

  async revokeAllSessions(userId: string, exceptId?: string): Promise<void> {
    if (exceptId) {
      await this.pool.query(
        `DELETE FROM user_sessions WHERE user_id = $1 AND id != $2;`,
        [userId, exceptId]
      );
    } else {
      await this.pool.query(`DELETE FROM user_sessions WHERE user_id = $1;`, [userId]);
    }
  }
}
