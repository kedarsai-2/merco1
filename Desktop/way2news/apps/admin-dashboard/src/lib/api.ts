import axios from 'axios'
import { env } from './env'
import { safeStorage } from './safe-storage'

export const api = axios.create({
  baseURL: env.VITE_API_BASE_URL,
  timeout: 12_000,
})

api.interceptors.request.use((config) => {
  const token = safeStorage.get('nexvaani.accessToken')
  if (token) config.headers.Authorization = `Bearer ${token}`
  return config
})

api.interceptors.response.use(undefined, async (error) => {
  const refreshToken = safeStorage.get('nexvaani.refreshToken')
  const original = error.config
  if (error.response?.status === 401 && refreshToken && !original?._retry) {
    original._retry = true
    try {
      const response = await axios.post(`${api.defaults.baseURL}/auth/refresh`, { refreshToken })
      safeStorage.set('nexvaani.accessToken', response.data.accessToken)
      safeStorage.set('nexvaani.refreshToken', response.data.refreshToken)
      original.headers.Authorization = `Bearer ${response.data.accessToken}`
      return api(original)
    } catch {
      safeStorage.remove('nexvaani.accessToken')
      safeStorage.remove('nexvaani.refreshToken')
      if (typeof window !== 'undefined') {
        window.location.href = '/login'
      }
      return Promise.reject(error)
    }
  }
  return Promise.reject(error)
})