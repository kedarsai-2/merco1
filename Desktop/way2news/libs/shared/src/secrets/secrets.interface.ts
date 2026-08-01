import { Injectable, Logger, OnModuleInit } from '@nestjs/common';

export interface SecretValue {
  value: string;
  metadata?: {
    version?: string;
    lastUpdated?: string;
    ttl?: number;
  };
}

export interface SecretConfig {
  provider: 'vault' | 'env';
  vault?: {
    url: string;
    token?: string;
    mountPath?: string;
    namespace?: string;
    timeout?: number;
  };
  envFallback?: boolean;
  failFast?: boolean;
}

export interface SecretsManager {
  getSecret(key: string, context?: Record<string, unknown>): Promise<SecretValue>;
  getSecretWithFallback(key: string, defaultValue: string): Promise<string>;
  validateRequiredSecrets(keys: string[]): Promise<void>;
  healthCheck(): Promise<boolean>;
}

export interface OnProductionStartup {
  validateProductionReadiness(): Promise<void>;
}