/**
 * Shared HTTP client for integration tests.
 * Addresses services directly via host ports (no nginx gateway for deterministic tests).
 */
import { request as httpRequest } from 'http';
import { request as httpsRequest } from 'https';
import { URL } from 'url';

export const SERVICES = {
  auth:    'http://localhost:3000',
  user:    'http://localhost:3001',
  content: 'http://localhost:3002',
  feed:    'http://localhost:3003',
} as const;

export type Service = keyof typeof SERVICES;

const HEALTH_PATHS: Record<Service, string> = {
  auth: '/v1/health',
  user: '/health',
  content: '/v1/health',
  feed: '/v1/health',
};

export interface ApiResponse<T = unknown> {
  status: number;
  headers: Record<string, string | string[] | undefined>;
  body: T;
  rawBody: string;
}

export interface RequestOptions {
  method?: string;
  body?: unknown;
  headers?: Record<string, string>;
  service?: Service;
}

export const FEED_OPTS: RequestOptions = { service: 'feed' };
export const USER_OPTS: RequestOptions = { service: 'user' };

function normalizePath(path: string): string {
  return path.startsWith('/') ? path : `/${path}`;
}

/** Routes requests to the correct microservice when `service` is not set explicitly. */
export function resolveServiceForPath(path: string, explicit?: Service): Service {
  if (explicit) {
    return explicit;
  }

  const normalized = normalizePath(path);
  if (normalized.startsWith('/v1/users/')) return 'user';
  if (
    normalized.startsWith('/v1/auth/otp/') ||
    normalized === '/v1/auth/refresh' ||
    normalized.startsWith('/v1/auth/logout')
  ) {
    return 'user';
  }
  if (normalized.startsWith('/v1/auth/')) return 'auth';
  if (normalized.startsWith('/v1/feed')) return 'feed';
  if (normalized === '/health') return 'user';
  return 'content';
}

function serviceBase(path: string, opts?: RequestOptions): string {
  return SERVICES[resolveServiceForPath(path, opts?.service)];
}

// ─── Core HTTP call ─────────────────────────────────────────────────────────────

async function httpCall<T>(
  base: string,
  path: string,
  opts: RequestOptions = {},
): Promise<ApiResponse<T>> {
  const url = new URL(path.startsWith('/') ? path : `/${path}`, base);
  const isHttps = url.protocol === 'https:';
  const reqFn = isHttps ? httpsRequest : httpRequest;

  const headers: Record<string, string> = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    ...(opts.headers ?? {}),
  };

  const bodyStr = opts.body !== undefined ? JSON.stringify(opts.body) : undefined;
  if (bodyStr) headers['Content-Length'] = String(Buffer.byteLength(bodyStr));

  return new Promise((resolve, reject) => {
    const req = reqFn(
      url,
      { method: opts.method ?? 'GET', headers },
      (res) => {
        const chunks: Buffer[] = [];
        res.on('data', (c: Buffer) => chunks.push(c));
        res.on('end', () => {
          const rawBody = Buffer.concat(chunks).toString('utf-8');
          let parsed: T;
          try { parsed = rawBody ? (JSON.parse(rawBody) as T) : ({} as T); }
          catch { parsed = rawBody as unknown as T; }
          resolve({
            status: res.statusCode ?? 0,
            headers: res.headers as Record<string, string | string[] | undefined>,
            body: parsed,
            rawBody,
          });
        });
      },
    );
    req.on('error', reject);
    if (bodyStr) req.write(bodyStr);
    req.end();
  });
}

// ─── Authenticated client wrapper ───────────────────────────────────────────────

function withAuth(token: string) {
  const ah = { Authorization: `Bearer ${token}` };
  return {
    get:    <T>(path: string, opts?: RequestOptions) =>
      httpCall<T>(serviceBase(path, opts), path, { method: 'GET',    headers: { ...ah, ...(opts?.headers ?? {}) }, ...opts }),
    post:   <T>(path: string, body?: unknown, opts?: RequestOptions) =>
      httpCall<T>(serviceBase(path, opts), path, { method: 'POST',   body, headers: { ...ah, ...(opts?.headers ?? {}) }, ...opts }),
    patch:  <T>(path: string, body?: unknown, opts?: RequestOptions) =>
      httpCall<T>(serviceBase(path, opts), path, { method: 'PATCH',  body, headers: { ...ah, ...(opts?.headers ?? {}) }, ...opts }),
    put:    <T>(path: string, body?: unknown, opts?: RequestOptions) =>
      httpCall<T>(serviceBase(path, opts), path, { method: 'PUT',    body, headers: { ...ah, ...(opts?.headers ?? {}) }, ...opts }),
    delete: <T>(path: string, opts?: RequestOptions) =>
      httpCall<T>(serviceBase(path, opts), path, { method: 'DELETE', headers: { ...ah, ...(opts?.headers ?? {}) }, ...opts }),
  };
}

// ─── Public API ───────────────────────────────────────────────────────────────

export const api = {
  get:    <T>(path: string, opts?: RequestOptions) =>
    httpCall<T>(serviceBase(path, opts), path, { method: 'GET',    headers: opts?.headers, ...opts }),
  post:   <T>(path: string, body?: unknown, opts?: RequestOptions) =>
    httpCall<T>(serviceBase(path, opts), path, { method: 'POST',   body, headers: opts?.headers, ...opts }),
  patch:  <T>(path: string, body?: unknown, opts?: RequestOptions) =>
    httpCall<T>(serviceBase(path, opts), path, { method: 'PATCH',  body, headers: opts?.headers, ...opts }),
  put:    <T>(path: string, body?: unknown, opts?: RequestOptions) =>
    httpCall<T>(serviceBase(path, opts), path, { method: 'PUT',    body, headers: opts?.headers, ...opts }),
  delete: <T>(path: string, opts?: RequestOptions) =>
    httpCall<T>(serviceBase(path, opts), path, { method: 'DELETE', headers: opts?.headers, ...opts }),
  withAuth,
};

/** Waits for a service to be healthy. */
export async function waitForService(service: Service, timeoutMs = 30_000): Promise<void> {
  const base = SERVICES[service];
  const path = HEALTH_PATHS[service];
  const deadline = Date.now() + timeoutMs;
  while (Date.now() < deadline) {
    try {
      const res = await httpCall<unknown>(base, path);
      if (res.status >= 200 && res.status < 300) return;
    } catch { /* not up yet */ }
    await new Promise((r) => setTimeout(r, 1_000));
  }
  throw new Error(`Service ${service} (${base}${path}) did not become healthy within ${timeoutMs}ms`);
}

/** Polls a condition until truthy or timeout. */
export async function poll<T>(
  fn: () => T | Promise<T>,
  timeoutMs = 10_000,
  intervalMs = 250,
): Promise<T> {
  const deadline = Date.now() + timeoutMs;
  while (Date.now() < deadline) {
    const result = await fn();
    if (result) return result;
    await new Promise((r) => setTimeout(r, intervalMs));
  }
  throw new Error(`Timed out after ${timeoutMs}ms`);
}
