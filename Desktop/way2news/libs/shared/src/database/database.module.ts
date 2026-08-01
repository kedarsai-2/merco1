import { Module } from '@nestjs/common';
import { Pool } from 'pg';
import { PG_POOL } from './database.constants';

export interface DatabaseConfig {
  host: string;
  port: number;
  database: string;
  user: string;
  password: string;
  poolMax: number;
}

@Module({
  providers: [
    {
      provide: PG_POOL,
      useFactory: async (): Promise<Pool> => {
        const { Pool } = await import('pg');
        const config: DatabaseConfig = {
          host: process.env.POSTGRES_HOST ?? 'localhost',
          port: parseInt(process.env.POSTGRES_PORT ?? '5432', 10),
          database: process.env.POSTGRES_DB ?? 'way2news',
          user: process.env.POSTGRES_USER ?? 'postgres',
          password: process.env.POSTGRES_PASSWORD ?? 'postgres',
          poolMax: parseInt(process.env.POSTGRES_POOL_MAX ?? '20', 10),
        };

        const pool = new Pool({
          ...config,
          max: config.poolMax,
          idleTimeoutMillis: 30000,
          connectionTimeoutMillis: 5000,
        });

        await pool.query('SELECT 1');
        return pool;
      },
    },
  ],
  exports: [PG_POOL],
})
export class DatabaseModule {}
