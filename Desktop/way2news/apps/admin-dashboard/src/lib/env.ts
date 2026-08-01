import { z } from 'zod'

const EnvSchema = z.object({
  VITE_API_BASE_URL: z.string().url().default('http://localhost:3000/v1'),
  VITE_FEATURE_DARK_MODE: z.enum(['true', 'false']).default('true'),
  VITE_FEATURE_ANALYTICS: z.enum(['true', 'false']).default('true'),
  VITE_FEATURE_REALTIME: z.enum(['true', 'false']).default('true'),
  VITE_FEATURE_PWA: z.enum(['true', 'false']).default('true'),
  VITE_ANALYTICS_ID: z.string().optional(),
  VITE_APP_NAME: z.string().default('Way2News'),
  VITE_APP_ENV: z.enum(['development', 'staging', 'production']).default('development'),
})

export type Env = z.infer<typeof EnvSchema>

export function parseEnv(input: Record<string, unknown>) {
  return EnvSchema.safeParse(input)
}

export function getEnv(input: Record<string, unknown> = import.meta.env) {
  const parsed = parseEnv(input)
  if (!parsed.success) {
    console.error('Invalid environment variables:', parsed.error.flatten().fieldErrors)
    throw new Error('Invalid environment configuration — check VITE_* variables.')
  }
  return parsed.data
}

export const env = getEnv()
