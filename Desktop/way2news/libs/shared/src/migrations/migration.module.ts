import { Module } from '@nestjs/common';
import { PG_POOL } from '../database/database.constants';
import { MigrationRunner, MigrationDefinition } from './migration-runner';

export interface MigrationModuleConfig {
  migrations: MigrationDefinition[];
  failOnPendingInProduction?: boolean;
}

@Module({})
export class MigrationModule {
  static forRoot(config: MigrationModuleConfig) {
    return {
      module: MigrationModule,
      providers: [
        {
          provide: 'MIGRATION_RUNNER',
          useFactory: async (pool: import('pg').Pool) => {
            const runner = new MigrationRunner(pool);

            if (config.failOnPendingInProduction ?? true) {
              const pendingCount = await runner.getPendingCount(config.migrations);
              if (pendingCount > 0) {
                throw new MigrationStartupError(
                  `${pendingCount} pending migrations must be applied before starting in production`,
                );
              }
            }

            await runner.run(config.migrations);

            return runner;
          },
          inject: [PG_POOL],
        },
      ],
      exports: ['MIGRATION_RUNNER'],
    };
  }
}

export class MigrationStartupError extends Error {
  constructor(message: string) {
    super(message);
    this.name = 'MigrationStartupError';
  }
}
