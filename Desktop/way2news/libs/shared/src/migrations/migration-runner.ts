import { Pool } from 'pg';
import { Logger } from '@nestjs/common';

export interface MigrationRow {
  version: string;
  name: string;
  executed_at: string;
  checksum: string;
}

export class MigrationRunner {
  private readonly logger = new Logger(MigrationRunner.name);

  constructor(private readonly pool: Pool) {}

  async initialize(): Promise<void> {
    await this.pool.query(`
      CREATE TABLE IF NOT EXISTS schema_migrations (
        version VARCHAR(50) PRIMARY KEY,
        name VARCHAR(255) NOT NULL,
        executed_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
        checksum VARCHAR(64) NOT NULL,
        created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
      );
    `);
  }

  async run(migrations: MigrationDefinition[]): Promise<string[]> {
    await this.initialize();

    const executed = await this.getExecutedMigrations();
    const executedVersions = new Set(executed.map((m) => m.version));
    const pending = migrations.filter((m) => !executedVersions.has(m.version));

    if (pending.length === 0) {
      this.logger.log('No pending migrations');
      return [];
    }

    this.logger.log(`Running ${pending.length} pending migrations`);

    const client = await this.pool.connect();
    const applied: string[] = [];

    try {
      await client.query('BEGIN');

      for (const migration of pending) {
        const checksum = this.computeChecksum(migration.sql);
        this.logger.log(`Running migration: ${migration.version} - ${migration.name}`);

        try {
          await client.query(migration.sql);
        } catch (error) {
          throw new Error(
            `Migration ${migration.version} failed: ${(error as Error).message}`,
          );
        }

        await client.query(
          'INSERT INTO schema_migrations (version, name, checksum) VALUES ($1, $2, $3)',
          [migration.version, migration.name, checksum],
        );

        applied.push(migration.version);
      }

      await client.query('COMMIT');
      this.logger.log(`Successfully applied ${applied.length} migrations`);
    } catch (error) {
      await client.query('ROLLBACK');
      this.logger.error(`Migration failed, rolled back: ${(error as Error).message}`);
      throw error;
    } finally {
      client.release();
    }

    return applied;
  }

  async getExecutedMigrations(): Promise<MigrationRow[]> {
    const result = await this.pool.query(
      'SELECT version, name, executed_at, checksum FROM schema_migrations ORDER BY version ASC',
    );
    return result.rows;
  }

  async getPendingCount(migrations: MigrationDefinition[]): Promise<number> {
    await this.initialize();
    const executed = await this.getExecutedMigrations();
    const executedVersions = new Set(executed.map((m) => m.version));
    return migrations.filter((m) => !executedVersions.has(m.version)).length;
  }

  async validateChecksums(migrations: MigrationDefinition[]): Promise<string[]> {
    const executed = await this.getExecutedMigrations();
    const executedMap = new Map(executed.map((m) => [m.version, m]));

    const mismatches: string[] = [];

    for (const migration of migrations) {
      const executedMigration = executedMap.get(migration.version);
      if (executedMigration) {
        const currentChecksum = this.computeChecksum(migration.sql);
        if (executedMigration.checksum !== currentChecksum) {
          mismatches.push(migration.version);
        }
      }
    }

    return mismatches;
  }

  private computeChecksum(content: string): string {
    const crypto = require('crypto');
    return crypto.createHash('sha256').update(content).digest('hex');
  }
}

export interface MigrationDefinition {
  version: string;
  name: string;
  sql: string;
}

export class MigrationError extends Error {
  constructor(message: string) {
    super(message);
    this.name = 'MigrationError';
  }
}
