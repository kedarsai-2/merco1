// Runs integration tests against live services inside Docker.
// Services must be up and healthy before this runs (see run-integration-tests.sh).
module.exports = {
  preset: 'ts-jest',
  testEnvironment: 'node',
  roots: ['<rootDir>/src'],
  testMatch: ['**/*.spec.ts'],
  transform: {
    '^.+\\.tsx?$': ['ts-jest', {
      tsconfig: '<rootDir>/../../tsconfig.base.json',
    }],
  },
  moduleNameMapper: {
    '^@/(.*)$': '<rootDir>/../../services/$1/src/$1',
  },
  setupFilesAfterEnv: [],
  testTimeout: 30_000,
  verbose: true,
  // Run serially so auth/health tests warm up before others
  maxWorkers: 1,
};
