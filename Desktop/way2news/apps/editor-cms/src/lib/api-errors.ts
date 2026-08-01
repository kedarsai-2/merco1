import axios from 'axios'

export function getApiErrorMessage(error: unknown, fallback = 'Something went wrong. Please try again.'): string {
  if (axios.isAxiosError(error)) {
    const data = error.response?.data
    if (data && typeof data === 'object') {
      const message = (data as { message?: unknown }).message
      if (typeof message === 'string' && message.trim()) return message
      const err = (data as { error?: unknown }).error
      if (typeof err === 'string' && err.trim()) return err
    }
    if (error.code === 'ERR_NETWORK') {
      return 'Could not reach the server. Check your connection and try again.'
    }
    const status = error.response?.status
    if (status === 401) return 'Please sign in again to continue.'
    if (status === 403) return "You don't have permission to do that."
    if (status === 404) return 'The requested item was not found.'
    if (status === 429) return 'Too many requests. Please wait a moment.'
    if (status && status >= 500) return 'Our servers are having trouble. Try again shortly.'
  }
  if (error instanceof Error && error.message.trim()) return error.message
  return fallback
}

export const DEMO_DATA_WARNING =
  'Could not reach the server. Showing demo data until the connection is restored.'
