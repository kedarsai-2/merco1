import { Logger } from '@nestjs/common';

type BootstrapSecretsOptions = {
  serviceName: string;
  requiredSecrets: string[];
  optionalSecrets?: string[];
};

type VaultReadResponse = {
  data?: {
    data?: Record<string, string>;
  };
};

const PLACEHOLDER_MARKERS = ['replace-with', 'change-me'];

export async function bootstrapSecrets(options: BootstrapSecretsOptions): Promise<void> {
  const logger = new Logger('SecretsBootstrap');
  const nodeEnv = process.env.NODE_ENV ?? 'development';
  const isProduction = nodeEnv === 'production';
  const vaultEnabled = process.env.VAULT_ENABLED === 'true';
  const failFast = isProduction ? process.env.VAULT_FAIL_FAST !== 'false' : false;
  const envFallback = process.env.VAULT_ENV_FALLBACK !== 'false';

  if (vaultEnabled) {
    const vaultUrl = process.env.VAULT_URL;
    if (!vaultUrl) {
      throw new Error(`[${options.serviceName}] VAULT_ENABLED=true but VAULT_URL is not set`);
    }

    for (const key of options.requiredSecrets) {
      if (isUsableSecret(process.env[key])) {
        continue;
      }

      const value = await readVaultSecret({
        key,
        serviceName: options.serviceName,
        failFast,
        envFallback
      });

      if (value) {
        process.env[key] = value;
      }
    }
  }

  for (const key of options.requiredSecrets) {
    if (!isUsableSecret(process.env[key])) {
      throw new Error(
        `[${options.serviceName}] Missing required secret ${key}. Configure Vault or set env var directly.`
      );
    }
  }

  for (const key of options.optionalSecrets ?? []) {
    if (!isUsableSecret(process.env[key])) {
      logger.warn(`[${options.serviceName}] Optional secret ${key} is not set`);
    }
  }
}

async function readVaultSecret(params: {
  key: string;
  serviceName: string;
  failFast: boolean;
  envFallback: boolean;
}): Promise<string | undefined> {
  const { key, serviceName, failFast, envFallback } = params;
  const vaultUrl = process.env.VAULT_URL as string;
  const mountPath = process.env.VAULT_MOUNT_PATH ?? 'secret';
  const timeoutMs = Number(process.env.VAULT_TIMEOUT_MS ?? '5000');
  const namespace = process.env.VAULT_NAMESPACE;
  const token = process.env.VAULT_TOKEN;
  const path = `${vaultUrl}/v1/${mountPath}/data/${key}`;

  const headers: Record<string, string> = {};
  if (token) {
    headers['X-Vault-Token'] = token;
  }
  if (namespace) {
    headers['X-Vault-Namespace'] = namespace;
  }

  try {
    const response = await fetch(path, {
      method: 'GET',
      headers,
      signal: AbortSignal.timeout(timeoutMs)
    });

    if (!response.ok) {
      if (!failFast || envFallback) {
        return undefined;
      }
      throw new Error(`Vault returned ${response.status}`);
    }

    const payload = (await response.json()) as VaultReadResponse;
    const values = payload?.data?.data;
    const value = values?.[key] ?? (values ? Object.values(values)[0] : undefined);

    if (!isUsableSecret(value)) {
      if (!failFast || envFallback) {
        return undefined;
      }
      throw new Error('Vault secret payload missing value');
    }

    return value;
  } catch (error) {
    if (!failFast || envFallback) {
      return undefined;
    }
    throw new Error(`[${serviceName}] Failed reading ${key} from Vault: ${(error as Error).message}`);
  }
}

function isUsableSecret(value: string | undefined): value is string {
  if (!value || value.trim() === '') {
    return false;
  }

  const normalized = value.toLowerCase();
  return !PLACEHOLDER_MARKERS.some((marker) => normalized.includes(marker));
}
