import { Injectable, Logger, OnModuleInit } from '@nestjs/common';
import { Pool } from 'pg';
import { PG_POOL } from './database.constants';
import { Inject } from '@nestjs/common';
import { createHash } from 'crypto';
import { readFileSync, readdirSync } from 'fs';
import { join } from 'path';

@Injectable()
export class MigrationService implements OnModuleInit {
  private readonly logger = new Logger(MigrationService.name);
  private readonly isProduction: boolean;

  constructor(@Inject(PG_POOL) private readonly pool: Pool) {
    this.isProduction = process.env.NODE_ENV === 'production';
  }

  async onModuleInit(): Promise<void> {
    const skipMigrations = process.env.SKIP_MIGRATIONS === 'true';
    if (skipMigrations) {
      this.logger.warn('Skipping migrations — SKIP_MIGRATIONS=true');
      return;
    }

    await this.runMigrations();
  }

  private async runMigrations(): Promise<void> {
    const migrationsDir = join(process.cwd(), 'migrations');

    let files: string[];
    try {
      files = readdirSync(migrationsDir)
        .filter((f) => f.endsWith('.sql'))
        .sort();
    } catch {
      this.logger.warn(`No migrations directory found at ${migrationsDir}`);
      return;
    }

    await this.ensureMigrationTable();

    const executed = await this.getExecutedVersions();
    const executedSet = new Set(executed);

    const pending = files.filter((f) => !executedSet.has(f.replace('.sql', '')));

    if (pending.length === 0) {
      this.logger.log('All migrations already applied');
      return;
    }

    this.logger.log(`Applying ${pending.length} pending migration(s)`);

    const client = await this.pool.connect();
    try {
      await client.query('BEGIN');

      for (const file of pending) {
        const version = file.replace('.sql', '');
        const sql = readFileSync(join(migrationsDir, file), 'utf-8');

        this.logger.log(`Running migration: ${file}`);

        await client.query(sql);

        await client.query(
          `INSERT INTO schema_migrations (version, name, checksum) VALUES ($1, $2, $3) ON CONFLICT (version) DO NOTHING`,
          [version, file, this.checksum(sql)],
        );
      }

      await client.query('COMMIT');
      this.logger.log('All migrations applied successfully');
    } catch (error) {
      await client.query('ROLLBACK');
      this.logger.error(`Migration failed: ${(error as Error).message}`);
      throw error;
    } finally {
      client.release();
    }
  }

  private async ensureMigrationTable(): Promise<void> {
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

  private async getExecutedVersions(): Promise<string[]> {
    const result = await this.pool.query('SELECT version FROM schema_migrations ORDER BY version ASC');
    return result.rows.map((r) => r.version);
  }

  private checksum(content: string): string {
    return createHash('sha256').update(content).digest('hex');
  }
}
