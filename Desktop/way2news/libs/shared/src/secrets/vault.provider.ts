import { Injectable, Logger, OnModuleInit } from '@nestjs/common';
import {
  SecretsManager,
  SecretValue,
  SecretConfig,
} from './secrets.interface';

@Injectable()
export class VaultSecretsProvider implements SecretsManager, OnModuleInit {
  private readonly logger = new Logger(VaultSecretsProvider.name);
  private readonly config: SecretConfig;
  private health: boolean | null = null;

  constructor(config: SecretConfig) {
    this.config = config;
  }

  async onModuleInit(): Promise<void> {
    if (this.config.provider === 'vault' && this.config.failFast) {
      const healthy = await this.healthCheck();
      if (!healthy) {
        throw new Error(
          `[VaultSecretsProvider] Vault health check failed at startup. ` +
            `VAULT_URL=${this.config.vault?.url}. Fix Vault connectivity before starting in production.`,
        );
      }
      this.logger.log('VaultSecretsProvider: health check passed');
    }
  }

  async getSecret(key: string, context?: Record<string, unknown>): Promise<SecretValue> {
    if (this.config.provider === 'vault') {
      return this.fetchFromVault(key, context);
    }
    return this.getFromEnv(key);
  }

  async getSecretWithFallback(key: string, defaultValue: string): Promise<string> {
    try {
      const secret = await this.getSecret(key);
      return secret.value;
    } catch {
      this.logger.warn(`Secret ${key} not found, using fallback`);
      return defaultValue;
    }
  }

  async validateRequiredSecrets(keys: string[]): Promise<void> {
    const missing: string[] = [];
    for (const key of keys) {
      try {
        await this.getSecret(key);
      } catch {
        missing.push(key);
      }
    }
    if (missing.length > 0) {
      throw new Error(
        `Missing required secrets: ${missing.join(', ')}. ` +
          `Set these environment variables or configure Vault.`,
      );
    }
  }

  async healthCheck(): Promise<boolean> {
    if (this.config.provider !== 'vault') {
      this.health = true;
      return true;
    }
    try {
      const url = `${this.config.vault!.url}/v1/sys/health`;
      const opts: RequestInit = {
        signal: AbortSignal.timeout(this.config.vault!.timeout ?? 5000),
        headers: {
          'X-Vault-Namespace': this.config.vault!.namespace ?? '',
          ...(this.config.vault!.token
            ? { 'X-Vault-Token': this.config.vault!.token }
            : {}),
        },
      };
      const res = await fetch(url, opts);
      this.health = res.ok || res.status === 429;
      return this.health;
    } catch (err) {
      this.logger.error(`Vault health check failed: ${(err as Error).message}`);
      this.health = false;
      return false;
    }
  }

  private async fetchFromVault(
    key: string,
    context?: Record<string, unknown>,
  ): Promise<SecretValue> {
    const { url, mountPath = 'secret', namespace, token, timeout = 5000 } =
      this.config.vault!;
    const vaultPath = `${mountPath}/data/${key}`;
    const fullUrl = `${url}/v1/${vaultPath}`;

    const headers: Record<string, string> = {
      'Content-Type': 'application/json',
      ...(namespace ? { 'X-Vault-Namespace': namespace } : {}),
      ...(token ? { 'X-Vault-Token': token } : {}),
    };

    try {
      const res = await fetch(fullUrl, {
        method: 'GET',
        signal: AbortSignal.timeout(timeout),
        headers,
      });

      if (!res.ok) {
        if (res.status === 404) {
          if (this.config.envFallback) {
            this.logger.warn(
              `Vault key not found: ${key}, falling back to env var`,
            );
            return this.getFromEnv(key);
          }
          throw new Error(`Vault secret not found: ${key}`);
        }
        throw new Error(`Vault responded ${res.status} for key: ${key}`);
      }

      const body = (await res.json()) as {
        data?: { data?: Record<string, string>; metadata?: Record<string, unknown> };
      };
      const secretData = body?.data?.data;
      if (!secretData || Object.keys(secretData).length === 0) {
        throw new Error(`Vault secret empty or invalid: ${key}`);
      }

      return {
        value: Object.values(secretData)[0] as string,
        metadata: {
          version: (body?.data?.metadata as Record<string, unknown>)?.version as string,
          lastUpdated: (body?.data?.metadata as Record<string, unknown>)
            ?.last_updated as string,
        },
      };
    } catch (err) {
      if (this.config.envFallback && (err as Error).message.includes('not found')) {
        this.logger.warn(`Vault fetch failed for ${key}, falling back to env`);
        return this.getFromEnv(key);
      }
      throw err;
    }
  }

  private getFromEnv(key: string): SecretValue {
    const value = process.env[key];
    if (value === undefined) {
      throw new Error(`Environment variable not set: ${key}`);
    }
    return { value };
  }
}
