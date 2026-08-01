import { Logger } from '@nestjs/common';

export interface ProductionSecrets {
  JWT_SECRET: string;
  POSTGRES_PASSWORD: string;
  REDIS_PASSWORD?: string;
  KAFKA_SASL_PASSWORD?: string;
}

const REQUIRED_PROD_SECRETS: Array<keyof ProductionSecrets> = [
  'JWT_SECRET',
  'POSTGRES_PASSWORD',
];

const WARN_PROD_SECRETS: Array<keyof ProductionSecrets> = [
  'REDIS_PASSWORD',
  'KAFKA_SASL_PASSWORD',
];

export async function validateProductionStartup(): Promise<void> {
  if (process.env.NODE_ENV !== 'production') return;

  const logger = new Logger('ProductionStartup');
  logger.log('Validating production startup requirements...');

  for (const key of REQUIRED_PROD_SECRETS) {
    const value = process.env[key];
    if (!value || value.includes('replace-with') || value === 'change-me') {
      throw new Error(
        `[ProductionStartup] CRITICAL: Required secret ${key} is not set or contains a placeholder value. ` +
        `Set VAULT_ENABLED=true and configure Vault, or set ${key} directly.`,
      );
    }
  }

  for (const key of WARN_PROD_SECRETS) {
    const value = process.env[key];
    if (!value || value === '') {
      logger.warn(
        `[ProductionStartup] WARNING: Optional secret ${key} is not set. ` +
        `Some features may be degraded.`,
      );
    }
  }

  const vaultEnabled = process.env.VAULT_ENABLED === 'true';
  if (vaultEnabled) {
    const vaultUrl = process.env.VAULT_URL;
    if (!vaultUrl) {
      throw new Error(
        '[ProductionStartup] CRITICAL: VAULT_ENABLED=true but VAULT_URL is not set.',
      );
    }

    logger.log(`Attempting Vault health check at ${vaultUrl}...`);
    try {
      const controller = new AbortController();
      const timeout = setTimeout(() => controller.abort(), 5000);
      const res = await fetch(`${vaultUrl}/v1/sys/health`, {
        signal: controller.signal,
        headers: {
          'X-Vault-Token': process.env.VAULT_TOKEN ?? '',
          ...(process.env.VAULT_NAMESPACE
            ? { 'X-Vault-Namespace': process.env.VAULT_NAMESPACE }
            : {}),
        },
      });
      clearTimeout(timeout);
      if (!res.ok && res.status !== 429) {
        throw new Error(`Vault health check returned ${res.status}`);
      }
      logger.log('Vault health check passed');
    } catch (err) {
      if ((err as Error).name === 'AbortError') {
        throw new Error(
          '[ProductionStartup] CRITICAL: Vault health check timed out after 5s.',
        );
      }
      throw new Error(
        `[ProductionStartup] CRITICAL: Vault health check failed: ${(err as Error).message}`,
      );
    }
  }

  logger.log('Production startup validation passed');
}
