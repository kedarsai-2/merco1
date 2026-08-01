import axios from 'axios'
import { env } from './env'

export const api = axios.create({
  baseURL: env.VITE_API_BASE_URL,
  timeout: 12_000,
})

api.interceptors.request.use((config) => {
  const token = localStorage.getItem('way2news.accessToken')
  if (token) config.headers.Authorization = `Bearer ${token}`
  return config
})

api.interceptors.response.use(undefined, async (error) => {
  const refreshToken = localStorage.getItem('way2news.refreshToken')
  const original = error.config
  if (error.response?.status === 401 && refreshToken && !original?._retry) {
    original._retry = true
    try {
      const response = await axios.post(`${api.defaults.baseURL}/auth/refresh`, { refreshToken })
      localStorage.setItem('way2news.accessToken', response.data.accessToken)
      localStorage.setItem('way2news.refreshToken', response.data.refreshToken)
      original.headers.Authorization = `Bearer ${response.data.accessToken}`
      return api(original)
    } catch {
      localStorage.removeItem('way2news.accessToken')
      localStorage.removeItem('way2news.refreshToken')
      window.location.href = '/login'
      return Promise.reject(error)
    }
  }
  return Promise.reject(error)
})
