import { Module } from '@nestjs/common';
import { SecretsManager, SecretConfig } from './secrets.interface';
import { VaultSecretsProvider } from './vault.provider';

export const SECRETS_MANAGER = 'SECRETS_MANAGER';
export const VAULT_CONFIG = 'VAULT_CONFIG';
export const PRODUCTION_STARTUP = 'PRODUCTION_STARTUP';

@Module({})
export class SecretsModule {
  static forRoot() {
    return {
      module: SecretsModule,
      providers: [
        {
          provide: VAULT_CONFIG,
          useFactory: (): SecretConfig => {
            const nodeEnv = process.env.NODE_ENV ?? 'development';
            const useVault = process.env.VAULT_ENABLED === 'true';
            return {
              provider: useVault ? 'vault' : 'env',
              vault: useVault ? {
                url: process.env.VAULT_URL ?? '',
                token: process.env.VAULT_TOKEN,
                mountPath: process.env.VAULT_MOUNT_PATH ?? 'secret',
                namespace: process.env.VAULT_NAMESPACE,
                timeout: parseInt(process.env.VAULT_TIMEOUT ?? '5000', 10),
              } : undefined,
              envFallback: process.env.VAULT_ENV_FALLBACK !== 'false',
              failFast: nodeEnv === 'production' ? process.env.VAULT_FAIL_FAST !== 'false' : false,
            };
          },
        },
        {
          provide: SECRETS_MANAGER,
          useFactory: (vaultConfig: SecretConfig): SecretsManager => {
            if (vaultConfig.provider === 'vault') {
              return new VaultSecretsProvider(vaultConfig);
            }
            return new VaultSecretsProvider({ provider: 'vault', vault: undefined, envFallback: true, failFast: false });
          },
          inject: [VAULT_CONFIG],
        },
        {
          provide: PRODUCTION_STARTUP,
          useFactory: (secretsManager: SecretsManager) => {
            return {
              validateProductionReadiness: async () => {
                if (process.env.NODE_ENV === 'production') {
                  await secretsManager.validateRequiredSecrets(['JWT_SECRET', 'POSTGRES_PASSWORD', 'REDIS_PASSWORD']);
                  await secretsManager.healthCheck();
                }
              },
            };
          },
          inject: [SECRETS_MANAGER],
        },
      ],
      exports: [SECRETS_MANAGER, PRODUCTION_STARTUP],
    };
  }
}
