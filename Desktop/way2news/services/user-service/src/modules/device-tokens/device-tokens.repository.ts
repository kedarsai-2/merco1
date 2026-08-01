import { Inject, Injectable } from '@nestjs/common';
import { Pool } from 'pg';
import { PG_POOL } from '../database/database.constants';
import { RegisterDeviceTokenDto } from './dto/register-device-token.dto';

@Injectable()
export class DeviceTokensRepository {
  constructor(@Inject(PG_POOL) private readonly pool: Pool) {}

  async initSchema(): Promise<void> {
    await this.pool.query(`
      CREATE TABLE IF NOT EXISTS user_push_tokens (
        id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
        user_id UUID NOT NULL,
        token TEXT NOT NULL,
        platform VARCHAR(20) NOT NULL DEFAULT 'unknown',
        is_active BOOLEAN NOT NULL DEFAULT TRUE,
        created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
        updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
        UNIQUE(user_id, token)
      );
    `);

    await this.pool.query(`
      CREATE INDEX IF NOT EXISTS idx_user_push_tokens_user
      ON user_push_tokens(user_id, updated_at DESC);
    `);
  }

  async upsert(userId: string, payload: RegisterDeviceTokenDto) {
    const result = await this.pool.query(
      `
      INSERT INTO user_push_tokens (user_id, token, platform, is_active, updated_at)
      VALUES ($1, $2, $3, TRUE, NOW())
      ON CONFLICT (user_id, token)
      DO UPDATE SET
        platform = EXCLUDED.platform,
        is_active = TRUE,
        updated_at = NOW()
      RETURNING
        id,
        user_id AS "userId",
        token,
        platform,
        is_active AS "isActive",
        created_at AS "createdAt",
        updated_at AS "updatedAt";
      `,
      [userId, payload.token, payload.platform ?? 'unknown'],
    );

    return result.rows[0];
  }

  async list(userId: string) {
    const result = await this.pool.query(
      `
      SELECT
        id,
        user_id AS "userId",
        token,
        platform,
        is_active AS "isActive",
        created_at AS "createdAt",
        updated_at AS "updatedAt"
      FROM user_push_tokens
      WHERE user_id = $1 AND is_active = TRUE
      ORDER BY updated_at DESC;
      `,
      [userId],
    );
    return result.rows;
  }

  async deactivate(userId: string, token: string): Promise<boolean> {
    const result = await this.pool.query(
      `
      UPDATE user_push_tokens
      SET is_active = FALSE, updated_at = NOW()
      WHERE user_id = $1 AND token = $2;
      `,
      [userId, token],
    );
    return (result.rowCount ?? 0) > 0;
  }
}
