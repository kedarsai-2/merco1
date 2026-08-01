import { MigrationService } from './migration.service';
import { Pool } from 'pg';

// ---- helpers ----------------------------------------------------------------

const createMockPool = () => {
  const mockQuery = jest.fn();
  const mockRelease = jest.fn();
  return {
    query: mockQuery,
    connect: jest.fn().mockResolvedValue({
      query: mockQuery,
      release: mockRelease,
    }),
    release: mockRelease,
    __mockQuery: mockQuery,
    __mockRelease: mockRelease,
  } as any;
};

const poolMock = createMockPool();

describe('MigrationService', () => {
  let migrationService: MigrationService;

  beforeEach(async () => {
    jest.clearAllMocks();
    // Stub readdirSync / readFileSync
    jest.spyOn(require('fs'), 'readdirSync');
    jest.spyOn(require('fs'), 'readFileSync');

    // Create a fresh MigrationService instance per test using the real Pool mock
    // We need to bypass the decorator DI and call the constructor directly.
    // The @Inject(PG_POOL) parameter is resolved at runtime via Nest's DI container.
    // For unit testing, we instantiate the class directly with a mock pool.
    migrationService = new MigrationService(poolMock as unknown as Pool);
    poolMock.__mockQuery.mockResolvedValue({ rows: [] });
  });

  afterEach(() => {
    delete process.env.SKIP_MIGRATIONS;
    delete process.env.NODE_ENV;
  });

  describe('onModuleInit', () => {
    it('should skip migrations when SKIP_MIGRATIONS=true', () => {
      process.env.SKIP_MIGRATIONS = 'true';
      const svc = new MigrationService(poolMock as unknown as Pool);
      svc.onModuleInit();
      expect(poolMock.__mockQuery).not.toHaveBeenCalled();
    });

    it('should call runMigrations when SKIP_MIGRATIONS is not set', async () => {
      const fs = require('fs');
      fs.readdirSync.mockReturnValue([]);
      poolMock.__mockQuery.mockResolvedValueOnce({ rows: [] });

      const svc = new MigrationService(poolMock as unknown as Pool);
      const runSpy = jest.spyOn(svc as any, 'runMigrations').mockResolvedValue(undefined);
      svc.onModuleInit();
      expect(runSpy).toHaveBeenCalled();
    });
  });

  describe('ensureMigrationTable', () => {
    it('should create the schema_migrations table with correct columns', async () => {
      poolMock.__mockQuery.mockResolvedValueOnce({ rows: [] });

      await (migrationService as any).ensureMigrationTable();

      expect(poolMock.__mockQuery).toHaveBeenCalledWith(
        expect.stringContaining('CREATE TABLE IF NOT EXISTS schema_migrations'),
      );
      expect(poolMock.__mockQuery).toHaveBeenCalledWith(
        expect.stringContaining('PRIMARY KEY'),
      );
    });
  });

  describe('runMigrations - happy path', () => {
    it('should apply pending migrations and record them in schema_migrations', async () => {
      const fs = require('fs');
      fs.readdirSync.mockReturnValue(['001-init.sql', '002-add-column.sql']);
      fs.readFileSync.mockReturnValue('-- migration sql');

      poolMock.__mockQuery
        .mockResolvedValueOnce({ rows: [] }) // ensureMigrationTable
        .mockResolvedValueOnce({ rows: [] }) // getExecutedVersions
        .mockResolvedValueOnce({ rows: [] }) // run 001
        .mockResolvedValueOnce({ rows: [] }) // record 001
        .mockResolvedValueOnce({ rows: [] }) // run 002
        .mockResolvedValueOnce({ rows: [] }); // record 002

      await (migrationService as any).runMigrations();

      // Verify both INSERT INTO schema_migrations calls happened
      const insertCalls = poolMock.__mockQuery.mock.calls.filter((c: any[]) =>
        typeof c[0] === 'string' && c[0].includes('INSERT INTO schema_migrations'),
      );
      expect(insertCalls.length).toBe(2);
    });

    it('should skip already-applied migrations', async () => {
      const fs = require('fs');
      fs.readdirSync.mockReturnValue(['001-init.sql', '002-add-column.sql']);
      fs.readFileSync.mockReturnValue('-- sql');

      poolMock.__mockQuery
        .mockResolvedValueOnce({ rows: [] }) // ensureMigrationTable
        .mockResolvedValueOnce({ rows: [{ version: '001-init' }] }) // getExecutedVersions
        .mockResolvedValueOnce({ rows: [] }) // run 002 only
        .mockResolvedValueOnce({ rows: [] }); // record 002

      await (migrationService as any).runMigrations();

      // Only 002 should be executed; 001 is skipped
      // Total sql-execution calls = 1 (run 002) + 0 (run 001 skipped)
      const migrationRuns = poolMock.__mockQuery.mock.calls.filter((c: any[]) => {
        const sql = typeof c[0] === 'string' ? c[0].trim() : '';
        return (
          sql.length > 0 &&
          !sql.startsWith('CREATE TABLE') &&
          !sql.startsWith('SELECT') &&
          !sql.startsWith('INSERT') &&
          !sql.startsWith('BEGIN') &&
          !sql.startsWith('COMMIT') &&
          !sql.startsWith('ROLLBACK')
        );
      });
      expect(migrationRuns.length).toBe(1);
    });

    it('should log when no pending migrations exist', async () => {
      const fs = require('fs');
      fs.readdirSync.mockReturnValue([]);

      await (migrationService as any).runMigrations();

      expect(poolMock.__mockQuery).not.toHaveBeenCalledWith(
        expect.stringContaining('INSERT INTO schema_migrations'),
      );
    });

    it('should commit the transaction on success', async () => {
      const fs = require('fs');
      fs.readdirSync.mockReturnValue(['001-init.sql']);
      fs.readFileSync.mockReturnValue('-- sql');

      poolMock.__mockQuery.mockResolvedValueOnce({ rows: [] }); // all queries succeed

      await (migrationService as any).runMigrations();

      const commitCalls = poolMock.__mockQuery.mock.calls.filter((c: any[]) =>
        typeof c[0] === 'string' && c[0].trim() === 'COMMIT',
      );
      expect(commitCalls.length).toBeGreaterThanOrEqual(1);
    });
  });

  describe('Rollback on failure', () => {
    it('should rollback the transaction when a migration fails', async () => {
      const fs = require('fs');
      fs.readdirSync.mockReturnValue(['001-bad.sql', '002-good.sql']);
      fs.readFileSync.mockReturnValue('-- sql');

      poolMock.__mockQuery
        .mockResolvedValueOnce({ rows: [] }) // ensureMigrationTable
        .mockResolvedValueOnce({ rows: [] }) // getExecutedVersions
        .mockResolvedValueOnce({ rows: [] }) // run 001
        .mockResolvedValueOnce({ rows: [] }) // record 001
        .mockRejectedValueOnce(new Error('migration 002 failed')); // run 002 fails

      await expect((migrationService as any).runMigrations()).rejects.toThrow('migration 002 failed');

      const rollbackCalls = poolMock.__mockQuery.mock.calls.filter((c: any[]) =>
        typeof c[0] === 'string' && c[0].trim() === 'ROLLBACK',
      );
      expect(rollbackCalls.length).toBeGreaterThanOrEqual(1);
    });

    it('should release the client in the finally block', async () => {
      const fs = require('fs');
      fs.readdirSync.mockReturnValue(['001.sql']);
      fs.readFileSync.mockReturnValue('-- sql');
      poolMock.__mockQuery.mockResolvedValueOnce({ rows: [] });

      await (migrationService as any).runMigrations();

      expect(poolMock.__mockRelease).toHaveBeenCalled();
    });
  });

  describe('Production fail-fast', () => {
    it('should detect and attempt to apply pending migrations in production mode', async () => {
      const fs = require('fs');
      fs.readdirSync.mockReturnValue(['001-pending.sql']);
      fs.readFileSync.mockReturnValue('-- pending sql');

      process.env.NODE_ENV = 'production';
      delete process.env.SKIP_MIGRATIONS;

      const svc = new MigrationService(poolMock as unknown as Pool);
      await (svc as any).runMigrations();

      // The migration runner should attempt to apply the pending migration
      const insertCalls = poolMock.__mockQuery.mock.calls.filter((c: any[]) =>
        typeof c[0] === 'string' && c[0].includes('INSERT INTO schema_migrations'),
      );
      expect(insertCalls.length).toBe(1);
    });
  });

  describe('Checksum', () => {
    it('should compute a sha256 checksum of the migration SQL', async () => {
      const crypto = require('crypto');
      const fs = require('fs');
      const sqlContent = 'CREATE TABLE test (id UUID);';
      fs.readdirSync.mockReturnValue(['001.sql']);
      fs.readFileSync.mockReturnValue(sqlContent);

      poolMock.__mockQuery
        .mockResolvedValueOnce({ rows: [] }) // ensureMigrationTable
        .mockResolvedValueOnce({ rows: [] }) // getExecutedVersions
        .mockResolvedValueOnce({ rows: [] }) // run 001
        .mockResolvedValueOnce({ rows: [] }); // record 001

      await (migrationService as any).runMigrations();

      const checksum = crypto.createHash('sha256').update(sqlContent).digest('hex');

      const insertCalls = poolMock.__mockQuery.mock.calls.filter((c: any[]) =>
        typeof c[0] === 'string' && c[0].includes('INSERT INTO schema_migrations'),
      );
      expect(insertCalls.length).toBe(1);
      expect(insertCalls[0][1][2]).toBe(checksum);
    });
  });

  describe('Migration directory missing', () => {
    it('should log a warning and return when the migrations directory does not exist', async () => {
      const fs = require('fs');
      fs.readdirSync.mockImplementation(() => {
        throw new Error('ENOENT');
      });

      const svc = new MigrationService(poolMock as unknown as Pool);
      (svc as any).logger = ({
        warn: jest.fn(),
        log: jest.fn(),
        error: jest.fn(),
      } as any);

      await (svc as any).runMigrations();

      expect(poolMock.__mockQuery).not.toHaveBeenCalledWith(
        expect.stringContaining('INSERT INTO schema_migrations'),
      );
    });
  });
});
