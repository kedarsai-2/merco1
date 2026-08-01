import { describe, expect, it } from 'vitest'
import { getEnv, parseEnv } from '../../src/lib/env'

describe('env', () => {
  it('applies defaults for missing variables', () => {
    const result = parseEnv({})
    expect(result.success).toBe(true)
    if (result.success) {
      expect(result.data.VITE_API_BASE_URL).toBe('http://localhost:3000/v1')
      expect(result.data.VITE_APP_NAME).toBe('NexVaani')
      expect(result.data.VITE_APP_ENV).toBe('development')
    }
  })

  it('parses production configuration', () => {
    const result = getEnv({
      VITE_API_BASE_URL: 'https://api.nexvaani.com/v1',
      VITE_APP_NAME: 'NexVaani Admin',
      VITE_APP_ENV: 'production',
      VITE_FEATURE_DARK_MODE: 'true',
      VITE_FEATURE_ANALYTICS: 'true',
      VITE_FEATURE_REALTIME: 'false',
      VITE_FEATURE_PWA: 'true',
    })

    expect(result.VITE_API_BASE_URL).toBe('https://api.nexvaani.com/v1')
    expect(result.VITE_APP_ENV).toBe('production')
  })

  it('rejects invalid API URLs', () => {
    const result = parseEnv({ VITE_API_BASE_URL: 'not-a-url' })
    expect(result.success).toBe(false)
  })
})
