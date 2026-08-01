#!/usr/bin/env node

/**
 * Migration Check Script
 * Validates all SQL migration files have unique names and proper checksums
 */

const fs = require('fs');
const path = require('path');
const crypto = require('crypto');

const SERVICES_DIR = path.join(__dirname, '../services');

const services = fs.readdirSync(SERVICES_DIR).filter((dir) => {
  const migrationsPath = path.join(SERVICES_DIR, dir, 'migrations');
  return fs.statSync(migrationsPath).isDirectory();
});

const errors = [];
const warnings = [];
const checksums = new Map();

for (const service of services) {
  const migrationsPath = path.join(SERVICES_DIR, service, 'migrations');

  if (!fs.existsSync(migrationsPath)) {
    warnings.push(`${service}: No migrations directory found`);
    continue;
  }

  const migrationFiles = fs
    .readdirSync(migrationsPath)
    .filter((file) => file.endsWith('.sql'))
    .sort();

  if (migrationFiles.length === 0) {
    warnings.push(`${service}: No migration files found`);
    continue;
  }

  const seenNames = new Set();

  for (const file of migrationFiles) {
    const filePath = path.join(migrationsPath, file);
    const content = fs.readFileSync(filePath, 'utf8');

    // Check for unique names
    if (seenNames.has(file)) {
      errors.push(`${service}/${file}: Duplicate migration file name`);
    }
    seenNames.add(file);

    // Validate filename format (should be like 001_description.sql)
    const namePattern = /^\d{3}_[a-z_]+\.sql$/;
    if (!namePattern.test(file)) {
      errors.push(
        `${service}/${file}: Invalid filename format. Expected pattern: NNN_description.sql (e.g., 001_create_users_schema.sql)`,
      );
    }

    // Compute and track checksums
    const checksum = crypto.createHash('sha256').update(content).digest('hex');
    const checksumKey = `${service}/${file}`;

    if (checksums.has(checksum)) {
      errors.push(
        `${checksumKey}: Duplicate content checksum with ${checksums.get(checksum)}`,
      );
    }
    checksums.set(checksum, checksumKey);

    // Validate SQL content
    const trimmedContent = content.trim();
    if (!trimmedContent) {
      errors.push(`${service}/${file}: Migration file is empty`);
    }

    // Check for dangerous operations without proper transaction handling
    const dangerousOps = [
      { pattern: /DROP\s+TABLE/i, name: 'DROP TABLE' },
      { pattern: /DROP\s+INDEX/i, name: 'DROP INDEX' },
      { pattern: /TRUNCATE/i, name: 'TRUNCATE' },
      { pattern: /DROP\s+SCHEMA/i, name: 'DROP SCHEMA' },
    ];

    for (const op of dangerousOps) {
      if (op.pattern.test(content) && !/BEGIN/i.test(content)) {
        warnings.push(
          `${service}/${file}: Contains ${op.name} without explicit transaction (BEGIN)`,
        );
      }
    }
  }
}

// Report results
console.log('\n=== Migration Check Results ===\n');

if (warnings.length > 0) {
  console.log('Warnings:');
  warnings.forEach((w) => console.log(`  - ${w}`));
  console.log();
}

if (errors.length > 0) {
  console.log('Errors:');
  errors.forEach((e) => console.log(`  - ${e}`));
  console.log('\n❌ Migration check FAILED');
  process.exit(1);
} else {
  console.log('✅ All migration files are valid');
  process.exit(0);
}
