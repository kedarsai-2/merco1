import { Module } from '@nestjs/common';
import { Pool } from 'pg';
import { PG_POOL } from './database.constants';
import { MigrationService } from './migration.service';

@Module({
  providers: [
    {
      provide: PG_POOL,
      useFactory: async () => {
        const pgbouncerEnabled = process.env.PGBOUNCER_ENABLED === 'true';
        const pool = new Pool({
          host: pgbouncerEnabled
            ? process.env.PGBOUNCER_HOST ?? process.env.POSTGRES_HOST ?? 'localhost'
            : process.env.POSTGRES_HOST ?? 'localhost',
          port: pgbouncerEnabled
            ? Number(process.env.PGBOUNCER_PORT ?? process.env.POSTGRES_PORT ?? '6432')
            : process.env.POSTGRES_PORT ? Number(process.env.POSTGRES_PORT) : 5432,
          database: process.env.POSTGRES_DB ?? 'way2news',
          user: process.env.POSTGRES_USER ?? 'postgres',
          password: process.env.POSTGRES_PASSWORD ?? 'postgres',
          max: process.env.POSTGRES_POOL_MAX ? Number(process.env.POSTGRES_POOL_MAX) : 20,
          idleTimeoutMillis: 30000,
          connectionTimeoutMillis: 5000,
          ssl: process.env.POSTGRES_SSL_ENABLED === 'true'
            ? { rejectUnauthorized: process.env.POSTGRES_SSL_REJECT_UNAUTHORIZED !== 'false' }
            : undefined,
        });

        await pool.query('SELECT 1');
        return pool;
      }
    },
    MigrationService
  ],
  exports: [PG_POOL, MigrationService]
})
export class DatabaseModule {}
