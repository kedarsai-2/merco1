import { QueryClient, QueryClientProvider, useMutation, useQuery, useQueryClient } from '@tanstack/react-query'
import clsx from 'clsx'
import { AnimatePresence, motion } from 'framer-motion'
import {
  Area,
  AreaChart,
  Bar,
  BarChart,
  CartesianGrid,
  Cell,
  Line,
  LineChart,
  Pie,
  PieChart,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from 'recharts'
import {
  Bell,
  BookOpen,
  Building2,
  ChevronRight,
  CircleDollarSign,
  FileText,
  Globe2,
  LayoutDashboard,
  ListChecks,
  LogOut,
  Megaphone,
  Moon,
  Newspaper,
  Plus,
  Search,
  Settings,
  ShieldCheck,
  Sun,
  Tags,
  UserCog,
  Users,
  X,
} from 'lucide-react'
import { BrowserRouter, NavLink, Navigate, Route, Routes, useLocation } from 'react-router-dom'
import { useEffect, useRef, useState } from 'react'
import type React from 'react'
import { useForm } from 'react-hook-form'
import { z } from 'zod'
import { zodResolver } from '@hookform/resolvers/zod'
import { api } from './lib/api'
import { DEMO_DATA_WARNING, getApiErrorMessage } from './lib/api-errors'
import { compact, deriveAdminData, money, type AdminData, type Role, type Story } from './lib/adminData'
import { ErrorBoundary, LoadingSkeleton, MetricSkeleton, NetworkError } from './lib/error-boundary'
import { ToastProvider, useToast } from './lib/toast'
import { env } from './lib/env'
import { safeStorage } from './lib/safe-storage'

const queryClient = new QueryClient({
  defaultOptions: {
    queries: {
      staleTime: 60_000,
      retry: 1,
      refetchOnWindowFocus: false,
    },
  },
})

// ─── Seed Data ────────────────────────────────────────────────────────────────

const seedData: AdminData = {
  users: [
    { id: 'u1', name: 'Lakshmi Devi', email: 'lakshmi@example.com', role: 'user', district: 'Guntur', status: 'active', joinedAt: '2026-06-12', reads: 184 },
    { id: 'u2', name: 'Ravi Kumar', email: 'ravi@example.com', role: 'user', district: 'Vijayawada', status: 'active', joinedAt: '2026-05-21', reads: 246 },
    { id: 'u3', name: 'Meera Shah', email: 'meera@example.com', role: 'user', district: 'Nashik', status: 'suspended', joinedAt: '2026-04-17', reads: 55 },
    { id: 'u4', name: 'Asha Nair', email: 'asha@example.com', role: 'user', district: 'Kochi', status: 'active', joinedAt: '2026-07-01', reads: 93 },
  ],
  reporters: [
    { id: 'r1', name: 'Ananya Rao', district: 'Guntur', language: 'Telugu', stories: 184, rating: 4.8, status: 'assigned' },
    { id: 'r2', name: 'Suresh Kumar', district: 'Hyderabad', language: 'Telugu', stories: 142, rating: 4.6, status: 'available' },
    { id: 'r3', name: 'Meera Iyer', district: 'Chennai', language: 'Tamil', stories: 98, rating: 4.7, status: 'available' },
    { id: 'r4', name: 'Rahul Patil', district: 'Nashik', language: 'Marathi', stories: 76, rating: 4.2, status: 'suspended' },
  ],
  editors: [
    { id: 'e1', name: 'Nandita Menon', district: 'South Desk', status: 'active', joinedAt: '2026-01-05' },
    { id: 'e2', name: 'Harish Singh', district: 'North Desk', status: 'active', joinedAt: '2026-02-14' },
  ],
  stories: [
    { id: 's1', title: 'Cabinet clears ₹2,400 crore irrigation package', category: 'Politics', language: 'Telugu', district: 'Guntur', reporter: 'Ananya Rao', status: 'published', views: 420000, publishedAt: '2026-07-07' },
    { id: 's2', title: 'Heatwave readiness mapped ward-by-ward', category: 'Health', language: 'Tamil', district: 'Chennai', reporter: 'Meera Iyer', status: 'pending', views: 0 },
    { id: 's3', title: 'Wholesale vegetable prices ease again', category: 'Business', language: 'Marathi', district: 'Nashik', reporter: 'Rahul Patil', status: 'draft', views: 0 },
    { id: 's4', title: 'Ranji quarter-final goes to final day', category: 'Sports', language: 'Telugu', district: 'Hyderabad', reporter: 'Suresh Kumar', status: 'published', views: 168000, publishedAt: '2026-07-06' },
  ],
  categories: [
    { id: 'c1', name: 'Politics', slug: 'politics', color: '#C0392B', stories: 410 },
    { id: 'c2', name: 'Sports', slug: 'sports', color: '#1A7F37', stories: 288 },
    { id: 'c3', name: 'Business', slug: 'business', color: '#B9770E', stories: 202 },
    { id: 'c4', name: 'Technology', slug: 'technology', color: '#2472C8', stories: 171 },
    { id: 'c5', name: 'Health', slug: 'health', color: '#059669', stories: 118 },
  ],
  languages: [
    { code: 'en', name: 'English', nativeName: 'English', active: true, readers: 980000 },
    { code: 'hi', name: 'Hindi', nativeName: 'हिंदी', active: true, readers: 1520000 },
    { code: 'te', name: 'Telugu', nativeName: 'తెలుగు', active: true, readers: 2100000 },
    { code: 'ta', name: 'Tamil', nativeName: 'தமிழ்', active: true, readers: 1260000 },
    { code: 'kn', name: 'Kannada', nativeName: 'ಕನ್ನಡ', active: true, readers: 840000 },
    { code: 'ml', name: 'Malayalam', nativeName: 'മലയാളം', active: false, readers: 420000 },
  ],
  ads: [
    { id: 'a1', campaign: 'Monsoon insurance awareness', placement: 'Home top banner', budget: 900000, spent: 614000, status: 'running' },
    { id: 'a2', campaign: 'Local retail festive sale', placement: 'Article inline', budget: 420000, spent: 420000, status: 'completed' },
    { id: 'a3', campaign: 'Health checkup drive', placement: 'District feed card', budget: 280000, spent: 86000, status: 'paused' },
  ],
  audits: [
    { id: 'log1', actor: 'Nandita Menon', action: 'Published story', target: 's1', createdAt: '2026-07-07 18:42', risk: 'low' },
    { id: 'log2', actor: 'Harish Singh', action: 'Suspended user', target: 'u3', createdAt: '2026-07-07 15:20', risk: 'medium' },
    { id: 'log3', actor: 'System', action: 'Rate-limit triggered', target: 'auth-service', createdAt: '2026-07-07 12:10', risk: 'high' },
  ],
  notifications: [
    { id: 'n1', title: 'Breaking irrigation package', audience: 'Telugu readers in AP', status: 'sent', deliveryRate: 98.2 },
    { id: 'n2', title: 'Evening digest', audience: 'All active readers', status: 'scheduled', deliveryRate: 0 },
    { id: 'n3', title: 'Sports final day alert', audience: 'Sports followers', status: 'draft', deliveryRate: 0 },
  ],
  analytics: [
    { day: 'Mon', readers: 820000, stories: 86, revenue: 420000 },
    { day: 'Tue', readers: 910000, stories: 94, revenue: 480000 },
    { day: 'Wed', readers: 1040000, stories: 108, revenue: 520000 },
    { day: 'Thu', readers: 1120000, stories: 117, revenue: 610000 },
    { day: 'Fri', readers: 1260000, stories: 122, revenue: 680000 },
    { day: 'Sat', readers: 1180000, stories: 105, revenue: 640000 },
    { day: 'Sun', readers: 1320000, stories: 111, revenue: 730000 },
  ],
}

// ─── Data Fetching ─────────────────────────────────────────────────────────────

async function fetchAdminData(): Promise<AdminData> {
  try {
    const [articles, categories, analytics, notifications, me] = await Promise.allSettled([
      api.get('/articles', { params: { limit: '100' } }),
      api.get('/categories'),
      api.get('/analytics/dashboard'),
      api.get('/notifications'),
      api.get('/users/me'),
    ])
    return deriveAdminData(seedData, { articles, categories, analytics, notifications, me })
  } catch {
    return { ...seedData, loadWarning: DEMO_DATA_WARNING }
  }
}

function useAdminData() {
  return useQuery({ queryKey: ['admin-data'], queryFn: fetchAdminData })
}

// ─── Auth ────────────────────────────────────────────────────────────────────

type AuthUser = { id: string; name: string; role: Role; email: string }

function getStoredToken() {
  return safeStorage.get('way2news.accessToken')
}
function getStoredUser(): AuthUser | null {
  const raw = safeStorage.get('way2news.user')
  if (!raw) return null
  try { return JSON.parse(raw) as AuthUser } catch { return null }
}

// ─── App Root ─────────────────────────────────────────────────────────────────

function App() {
  return (
    <ErrorBoundary>
      <ToastProvider>
        <QueryClientProvider client={queryClient}>
          <BrowserRouter>
            <AuthGate />
          </BrowserRouter>
        </QueryClientProvider>
      </ToastProvider>
    </ErrorBoundary>
  )
}

function AuthGate() {
  const token = getStoredToken()
  const user = getStoredUser()

  if (!token || !user) {
    return <LoginPage onLogin={() => {}} />
  }

  return <AdminShell user={user} />
}

// ─── Login Page ────────────────────────────────────────────────────────────────

function LoginPage({ onLogin }: { onLogin: (user: AuthUser) => void }) {
  const [loading, setLoading] = useState(false)
  const [email, setEmail] = useState('')
  const [password, setPassword] = useState('')
  const [error, setError] = useState('')

  const handleLogin = async (e: React.FormEvent<HTMLFormElement>) => {
    e.preventDefault()
    if (!email || !password) {
      setError('Please enter email and password.')
      return
    }
    setLoading(true)
    setError('')
    try {
      const { data } = await api.post('/auth/token', {
        grant_type: 'password',
        email,
        password,
        client_id: 'admin-console',
      })
      safeStorage.set('way2news.accessToken', data.accessToken)
      safeStorage.set('way2news.refreshToken', data.refreshToken ?? '')
      const user: AuthUser = { id: data.sub ?? email, name: data.name ?? email.split('@')[0], role: data.role ?? 'admin', email }
      safeStorage.set('way2news.user', JSON.stringify(user))
      onLogin(user)
    } catch (err) {
      setError(getApiErrorMessage(err, 'Login failed. Check your credentials.'))
    } finally {
      setLoading(false)
    }
  }

  const accent = '#C0392B'
  const bg = '#F7F6F3'
  const surface = '#FFFFFF'
  const border = '#E4E2DC'
  const muted = '#9C9A94'
  const danger = '#C0392B'

  return (
    <div className="flex min-h-screen items-center justify-center" style={{ backgroundColor: bg }}>
      <motion.div
        initial={{ opacity: 0, y: 20 }}
        animate={{ opacity: 1, y: 0 }}
        transition={{ duration: 0.3 }}
        className="w-full max-w-md rounded-3xl border p-8 shadow-sm"
        style={{ backgroundColor: surface, borderColor: border }}
      >
        <div className="mb-8 flex items-center gap-3">
          <div className="flex size-12 items-center justify-center rounded-2xl text-white" style={{ backgroundColor: accent }}>
            <Newspaper size={26} />
          </div>
          <div>
            <p className="text-2xl font-black tracking-tight" style={{ color: '#1A1A18' }}>{env.VITE_APP_NAME}</p>
            <p className="text-xs font-semibold uppercase tracking-widest" style={{ color: muted }}>Admin Console</p>
          </div>
        </div>

        <form onSubmit={handleLogin} className="space-y-5">
          <div className="space-y-1.5">
            <label className="text-sm font-bold" style={{ color: '#6B6963' }}>Email address</label>
            <input
              type="email"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              placeholder="admin@way2news.local"
              autoComplete="username"
              className="w-full rounded-2xl border px-4 py-3 text-sm font-medium outline-none transition-colors focus:border-2 focus:border-[#C0392B] focus:ring-4"
              style={{ backgroundColor: '#FAFAF8', borderColor: border }}
            />
          </div>
          <div className="space-y-1.5">
            <label className="text-sm font-bold" style={{ color: '#6B6963' }}>Password</label>
            <input
              type="password"
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              placeholder="••••••••"
              autoComplete="current-password"
              className="w-full rounded-2xl border px-4 py-3 text-sm font-medium outline-none transition-colors focus:border-2 focus:border-[#C0392B] focus:ring-4"
              style={{ backgroundColor: '#FAFAF8', borderColor: border }}
            />
          </div>
          {error && (
            <p className="rounded-xl px-4 py-2 text-sm font-semibold" style={{ backgroundColor: '#FEF2F2', color: danger }}>{error}</p>
          )}
          <button
            type="submit"
            disabled={loading}
            className="w-full rounded-2xl py-3.5 text-sm font-black text-white transition-opacity disabled:opacity-50"
            style={{ backgroundColor: accent }}
          >
            {loading ? 'Signing in…' : 'Sign in'}
          </button>
        </form>

        <p className="mt-6 text-center text-xs font-semibold" style={{ color: muted }}>
          {env.VITE_APP_NAME} Admin Console &mdash; {env.VITE_APP_ENV}
        </p>
      </motion.div>
    </div>
  )
}

// ─── Admin Shell ───────────────────────────────────────────────────────────────

function AdminShell({ user }: { user: AuthUser }) {
  const queryClientRef = useRef(useQueryClient())
  const innerToast = useToast()
  const { data = seedData, isLoading } = useAdminData()
  const location = useLocation()
  const [dark, setDark] = useState(() => safeStorage.get('theme') === 'dark')
  const [showNotifs, setShowNotifs] = useState(false)
  const [showUserMenu, setShowUserMenu] = useState(false)
  const notifRef = useRef<HTMLDivElement>(null)
  const userMenuRef = useRef<HTMLDivElement>(null)

  const title = navItems.find((item) => location.pathname.startsWith(item.to))?.label ?? 'Dashboard'

  // Dark mode class on <html>
  useEffect(() => {
    document.documentElement.classList.toggle('dark', dark)
    safeStorage.set('theme', dark ? 'dark' : 'light')
  }, [dark])

  // Close dropdowns on outside click
  useEffect(() => {
    const handler = (e: MouseEvent) => {
      if (notifRef.current && !notifRef.current.contains(e.target as Node)) setShowNotifs(false)
      if (userMenuRef.current && !userMenuRef.current.contains(e.target as Node)) setShowUserMenu(false)
    }
    document.addEventListener('mousedown', handler)
    return () => document.removeEventListener('mousedown', handler)
  }, [])

  const handleLogout = () => {
    safeStorage.remove('way2news.accessToken')
    safeStorage.remove('way2news.refreshToken')
    safeStorage.remove('way2news.user')
    window.location.reload()
  }

  const bg = dark ? 'bg-[#111110]' : 'bg-[#F7F6F3]'
  const surface = dark ? 'bg-[#1C1C1A]' : 'bg-white'
  const border = dark ? 'border-[#2E2E2C]' : 'border-[#E4E2DC]'
  const muted = dark ? 'text-[#9C9A94]' : 'text-[#6B6963]'
  const primary = '#C0392B'
  const primaryLight = dark ? 'bg-[#2D1A17]' : 'bg-[#F9EBE9]'
  const primaryText = dark ? 'text-[#F87171]' : 'text-[#C0392B]'
  const text = dark ? 'text-[#EDEDEC]' : 'text-[#1A1A18]'

  return (
    <div className={`min-h-screen ${bg} ${text} transition-colors duration-200`}>
      <div className={`grid min-h-screen lg:grid-cols-[280px_1fr]`}>
        {/* Sidebar */}
        <aside className={`hidden border-r ${border} ${surface}/80 backdrop-blur lg:block`}>
          <div className={`flex h-20 items-center gap-3 border-b ${border} px-6`}>
            <div className={`flex size-11 items-center justify-center rounded-2xl text-white`} style={{ backgroundColor: primary }}>
              <Newspaper size={24} />
            </div>
            <div>
              <p className="text-lg font-black tracking-tight">{env.VITE_APP_NAME}</p>
              <p className="text-xs font-semibold uppercase tracking-widest" style={{ color: muted }}>Admin</p>
            </div>
          </div>
          <nav className="space-y-1 p-4">
            {navItems.map((item) => (
              <NavLink
                key={item.to}
                to={item.to}
                className={({ isActive }) =>
                  clsx(
                    'flex items-center gap-3 rounded-2xl px-4 py-3 text-sm font-semibold transition',
                    isActive ? `${primaryLight} ${primaryText}` : `${muted} hover:${bg} hover:${text}`,
                  )
                }
              >
                <item.icon size={18} />
                {item.label}
              </NavLink>
            ))}
          </nav>
        </aside>

        {/* Main */}
        <main className="min-w-0">
          <header className={`sticky top-0 z-20 border-b ${border} ${bg}/90 px-4 py-4 backdrop-blur md:px-8`}>
            <div className="flex flex-wrap items-center justify-between gap-3">
              <div>
                <p className={`text-xs font-bold uppercase tracking-widest ${primaryText}`} style={{ color: primary }}>Production Console</p>
                <h1 className="text-2xl font-black tracking-tight md:text-3xl">{title}</h1>
              </div>
              <div className="flex items-center gap-2">
                {/* Search */}
                <label className={`hidden items-center gap-2 rounded-2xl border ${border} ${surface} px-4 py-3 text-sm shadow-sm md:flex`}>
                  <Search size={16} className={muted} />
                  <input
                    className={`w-52 bg-transparent outline-none ${text}`}
                    placeholder="Search console…"
                    onKeyDown={(e) => {
                      if (e.key === 'Enter') innerToast.info('Search coming soon')
                    }}
                  />
                </label>

                {/* Dark mode toggle */}
                <button
                  onClick={() => setDark((d) => !d)}
                  className={`rounded-2xl border ${border} ${surface} p-3 shadow-sm transition-colors hover:${bg}`}
                  title="Toggle dark mode"
                >
                  {dark ? <Sun size={18} className={muted} /> : <Moon size={18} className={muted} />}
                </button>

                {/* Notifications */}
                <div ref={notifRef} className="relative">
                  <button
                    onClick={() => setShowNotifs((v) => !v)}
                    className={`rounded-2xl border ${border} ${surface} p-3 shadow-sm transition-colors hover:${bg}`}
                  >
                    <Bell size={18} className={muted} />
                    {data.notifications.filter((n) => n.status === 'sent').length > 0 && (
                      <span className="absolute right-2 top-2 size-2 rounded-full" style={{ backgroundColor: primary }} />
                    )}
                  </button>
                  {showNotifs && (
                    <div className={`absolute right-0 top-14 w-72 rounded-2xl border ${border} ${surface} shadow-lg z-50`}>
                      <div className={`flex items-center justify-between border-b ${border} px-4 py-3`}>
                        <p className="text-sm font-black">Notifications</p>
                        <button onClick={() => setShowNotifs(false)}><X size={14} className={muted} /></button>
                      </div>
                      {data.notifications.map((n) => (
                        <div key={n.id} className={`border-b ${border} px-4 py-3 last:border-0`}>
                          <p className="text-sm font-semibold">{n.title}</p>
                          <p className="text-xs" style={{ color: muted }}>{n.audience}</p>
                        </div>
                      ))}
                      {data.notifications.length === 0 && (
                        <p className="px-4 py-6 text-center text-sm" style={{ color: muted }}>No notifications</p>
                      )}
                    </div>
                  )}
                </div>

                {/* User menu */}
                <div ref={userMenuRef} className="relative">
                  <button
                    onClick={() => setShowUserMenu((v) => !v)}
                    className={`rounded-2xl border ${border} ${surface} px-4 py-3 text-sm font-bold shadow-sm transition-colors hover:${bg}`}
                    style={{ color: muted }}
                  >
                    {user.name.split(' ')[0]}
                  </button>
                  {showUserMenu && (
                    <div className={`absolute right-0 top-14 w-48 rounded-2xl border ${border} ${surface} shadow-lg z-50 overflow-hidden`}>
                      <div className={`border-b ${border} px-4 py-3`}>
                        <p className="text-sm font-black">{user.name}</p>
                        <p className="text-xs capitalize" style={{ color: muted }}>{user.role}</p>
                      </div>
                      <button
                        onClick={handleLogout}
                        className={`flex w-full items-center gap-2 px-4 py-3 text-sm font-semibold transition-colors hover:${bg}`}
                        style={{ color: primary }}
                      >
                        <LogOut size={14} />
                        Sign out
                      </button>
                    </div>
                  )}
                </div>
              </div>
            </div>
          </header>

          <div className="p-4 md:p-8">
            {isLoading ? (
              <LoadingState />
            ) : (
              <>
                {data.loadWarning ? (
                  <div className="mb-6">
                    <NetworkError
                      message={data.loadWarning}
                      onRetry={() => queryClientRef.current.invalidateQueries({ queryKey: ['admin-data'] })}
                    />
                  </div>
                ) : null}
                <AnimatePresence mode="wait">
                  <motion.div
                    key={location.pathname}
                    initial={{ opacity: 0, y: 12 }}
                    animate={{ opacity: 1, y: 0 }}
                    exit={{ opacity: 0, y: -8 }}
                    transition={{ duration: 0.18 }}
                  >
                    <Routes>
                      <Route index element={<Navigate to="/dashboard" replace />} />
                      <Route path="/dashboard" element={<DashboardPage data={data} />} />
                      <Route path="/users" element={<UsersPage data={data} />} />
                      <Route path="/reporters" element={<ReportersPage data={data} />} />
                      <Route path="/editors" element={<EditorsPage data={data} />} />
                      <Route path="/stories" element={<StoriesPage data={data} />} />
                      <Route path="/categories" element={<CategoriesPage data={data} />} />
                      <Route path="/languages" element={<LanguagesPage data={data} />} />
                      <Route path="/analytics" element={<AnalyticsPage data={data} />} />
                      <Route path="/notifications" element={<NotificationsPage data={data} />} />
                      <Route path="/advertisements" element={<AdvertisementsPage data={data} />} />
                      <Route path="/settings" element={<SettingsPage />} />
                      <Route path="/audit-logs" element={<AuditLogsPage data={data} />} />
                      <Route path="*" element={<NotFoundPage />} />
                    </Routes>
                  </motion.div>
                </AnimatePresence>
              </>
            )}
          </div>
        </main>
      </div>
    </div>
  )
}

function LoadingState() {
  return (
    <div className="space-y-6">
      <div className="grid gap-4 md:grid-cols-2 xl:grid-cols-4">
        {[0, 1, 2, 3].map((i) => <MetricSkeleton key={i} />)}
      </div>
      <LoadingSkeleton className="h-80 rounded-3xl" />
      <div className="grid gap-4 md:grid-cols-2">
        <LoadingSkeleton className="h-72 rounded-3xl" />
        <LoadingSkeleton className="h-72 rounded-3xl" />
      </div>
    </div>
  )
}

function NotFoundPage() {
  return (
    <div className="flex flex-col items-center justify-center py-24 text-center">
      <p className="text-6xl font-black" style={{ color: '#E4E2DC' }}>404</p>
      <h2 className="mt-4 text-2xl font-black">Page not found</h2>
      <p className="mt-2" style={{ color: '#9C9A94' }}>The page you are looking for does not exist.</p>
      <NavLink to="/dashboard" className="mt-6 rounded-2xl px-6 py-3 text-sm font-black text-white" style={{ backgroundColor: '#C0392B' }}>
        Go to Dashboard
      </NavLink>
    </div>
  )
}

// ─── Navigation ───────────────────────────────────────────────────────────────

const navItems = [
  { to: '/dashboard', label: 'Dashboard', icon: LayoutDashboard },
  { to: '/users', label: 'Users', icon: Users },
  { to: '/reporters', label: 'Reporters', icon: UserCog },
  { to: '/editors', label: 'Editors', icon: ShieldCheck },
  { to: '/stories', label: 'Stories', icon: FileText },
  { to: '/categories', label: 'Categories', icon: Tags },
  { to: '/languages', label: 'Languages', icon: Globe2 },
  { to: '/analytics', label: 'Analytics', icon: BarChartIcon },
  { to: '/notifications', label: 'Notifications', icon: Bell },
  { to: '/advertisements', label: 'Advertisements', icon: Megaphone },
  { to: '/settings', label: 'Settings', icon: Settings },
  { to: '/audit-logs', label: 'Audit Logs', icon: ListChecks },
] as const

// ─── Pages ─────────────────────────────────────────────────────────────────────

function DashboardPage({ data }: { data: AdminData }) {
  const activeUsers = data.users.filter((u) => u.status === 'active').length
  const published = data.stories.filter((s) => s.status === 'published').length
  const pending = data.stories.filter((s) => s.status === 'pending').length
  const revenue = data.analytics.at(-1)?.revenue ?? 0

  return (
    <div className="space-y-6">
      <div className="grid gap-4 md:grid-cols-2 xl:grid-cols-4">
        <MetricCard icon={Users} label="Active Users" value={compact(activeUsers)} helper="Across all districts" />
        <MetricCard icon={Newspaper} label="Published Stories" value={published.toString()} helper={`${pending} pending review`} />
        <MetricCard icon={CircleDollarSign} label="Daily Revenue" value={money(revenue)} helper="Ads + subscriptions" />
        <MetricCard icon={Building2} label="Districts Covered" value="128" helper="31 with live reporters" />
      </div>

      <div className="grid gap-6 xl:grid-cols-[1.4fr_0.8fr]">
        <Panel title="Reader Growth" action="Last 7 days">
          <div className="h-80">
            <ResponsiveContainer width="100%" height="100%">
              <AreaChart data={data.analytics}>
                <defs>
                  <linearGradient id="readers" x1="0" y1="0" x2="0" y2="1">
                    <stop offset="5%" stopColor="#C0392B" stopOpacity={0.35} />
                    <stop offset="95%" stopColor="#C0392B" stopOpacity={0} />
                  </linearGradient>
                </defs>
                <CartesianGrid strokeDasharray="3 3" stroke="#E4E2DC" />
                <XAxis dataKey="day" />
                <YAxis tickFormatter={compact} />
                <Tooltip formatter={(value) => compact(Number(value))} />
                <Area dataKey="readers" stroke="#C0392B" fill="url(#readers)" strokeWidth={3} />
              </AreaChart>
            </ResponsiveContainer>
          </div>
        </Panel>

        <Panel title="Story Mix" action="By category">
          <div className="h-80">
            <ResponsiveContainer width="100%" height="100%">
              <PieChart>
                <Pie data={data.categories} dataKey="stories" nameKey="name" outerRadius={110} innerRadius={58}>
                  {data.categories.map((entry) => (
                    <Cell key={entry.id} fill={entry.color} />
                  ))}
                </Pie>
                <Tooltip />
              </PieChart>
            </ResponsiveContainer>
          </div>
        </Panel>
      </div>

      <div className="grid gap-6 xl:grid-cols-2">
        <StoriesTable stories={data.stories.slice(0, 4)} />
        <AuditTable logs={data.audits} />
      </div>
    </div>
  )
}

function UsersPage({ data }: { data: AdminData }) {
  return (
    <CrudPage
      title="Users"
      description="Manage reader accounts, roles, suspensions, and district-level user activity."
      cta="Create User"
      form={<UserForm />}
    >
      <DataTable
        columns={['Name', 'Email', 'District', 'Status', 'Reads']}
        rows={data.users.map((user) => [
          user.name,
          user.email,
          user.district,
          <StatusPill key={user.id} tone={user.status === 'active' ? 'green' : 'red'}>{user.status}</StatusPill>,
          compact(user.reads),
        ])}
      />
    </CrudPage>
  )
}

function ReportersPage({ data }: { data: AdminData }) {
  return (
    <CrudPage title="Reporters" description="Track field reporters, assignment load, language coverage, and quality ratings." cta="Add Reporter" form={<ReporterForm />}>
      <DataTable
        columns={['Reporter', 'District', 'Language', 'Stories', 'Rating', 'Status']}
        rows={data.reporters.map((reporter) => [
          reporter.name,
          reporter.district,
          reporter.language,
          compact(reporter.stories),
          reporter.rating.toFixed(1),
          <StatusPill key={reporter.id} tone={reporter.status === 'suspended' ? 'red' : reporter.status === 'assigned' ? 'amber' : 'green'}>{reporter.status}</StatusPill>,
        ])}
      />
    </CrudPage>
  )
}

function EditorsPage({ data }: { data: AdminData }) {
  return (
    <CrudPage title="Editors" description="Manage review teams and editorial permissions." cta="Invite Editor" form={<EditorForm />}>
      <DataTable
        columns={['Name', 'Desk', 'Status']}
        rows={data.editors.map((editor) => [
          editor.name,
          editor.district,
          <StatusPill key={editor.id} tone="green">{editor.status}</StatusPill>,
        ])}
      />
    </CrudPage>
  )
}

function StoriesPage({ data }: { data: AdminData }) {
  return (
    <CrudPage title="Stories" description="Audit story lifecycle from draft to publication." cta="New Story" form={<StoryForm />}>
      <StoriesTable stories={data.stories} />
    </CrudPage>
  )
}

function CategoriesPage({ data }: { data: AdminData }) {
  return (
    <CrudPage title="Categories" description="Configure category taxonomy and feed colours." cta="Add Category" form={<CategoryForm />}>
      <div className="grid gap-4 md:grid-cols-2 xl:grid-cols-3">
        {data.categories.map((category) => (
          <div key={category.id} className="rounded-3xl border border-[#E4E2DC] bg-white p-5 shadow-sm">
            <div className="mb-4 flex items-center justify-between">
              <span className="size-4 rounded-full" style={{ backgroundColor: category.color }} />
              <span className="rounded-full bg-[#F7F6F3] px-3 py-1 text-xs font-bold text-[#6B6963]">{compact(category.stories)} stories</span>
            </div>
            <h3 className="text-lg font-black">{category.name}</h3>
            <p className="text-sm text-[#6B6963]">/{category.slug}</p>
          </div>
        ))}
      </div>
    </CrudPage>
  )
}

function LanguagesPage({ data }: { data: AdminData }) {
  return (
    <CrudPage title="Languages" description="Enable regional languages and monitor reader coverage." cta="Add Language" form={<LanguageForm />}>
      <DataTable
        columns={['Code', 'Language', 'Native', 'Readers', 'Status']}
        rows={data.languages.map((language) => [
          language.code,
          language.name,
          language.nativeName,
          compact(language.readers),
          <StatusPill key={language.code} tone={language.active ? 'green' : 'gray'}>{language.active ? 'active' : 'disabled'}</StatusPill>,
        ])}
      />
    </CrudPage>
  )
}

function AnalyticsPage({ data }: { data: AdminData }) {
  return (
    <div className="space-y-6">
      <div className="grid gap-6 xl:grid-cols-2">
        <Panel title="Stories Published" action="Daily">
          <ChartBox>
            <BarChart data={data.analytics}>
              <CartesianGrid strokeDasharray="3 3" stroke="#E4E2DC" />
              <XAxis dataKey="day" />
              <YAxis />
              <Tooltip />
              <Bar dataKey="stories" fill="#2472C8" radius={[8, 8, 0, 0]} />
            </BarChart>
          </ChartBox>
        </Panel>
        <Panel title="Revenue" action="Daily">
          <ChartBox>
            <LineChart data={data.analytics}>
              <CartesianGrid strokeDasharray="3 3" stroke="#E4E2DC" />
              <XAxis dataKey="day" />
              <YAxis tickFormatter={(value) => money(Number(value))} />
              <Tooltip formatter={(value) => money(Number(value))} />
              <Line type="monotone" dataKey="revenue" stroke="#1A7F37" strokeWidth={3} />
            </LineChart>
          </ChartBox>
        </Panel>
      </div>
      <Panel title="Category Performance">
        <DataTable
          columns={['Category', 'Stories', 'Share']}
          rows={data.categories.map((category) => [
            category.name,
            compact(category.stories),
            `${Math.round((category.stories / data.categories.reduce((sum, c) => sum + c.stories, 0)) * 100)}%`,
          ])}
        />
      </Panel>
    </div>
  )
}

function NotificationsPage({ data }: { data: AdminData }) {
  return (
    <CrudPage title="Notifications" description="Create and monitor push campaigns." cta="Create Campaign" form={<NotificationForm />}>
      <DataTable
        columns={['Title', 'Audience', 'Status', 'Delivery']}
        rows={data.notifications.map((item) => [
          item.title,
          item.audience,
          <StatusPill key={item.id} tone={item.status === 'sent' ? 'green' : item.status === 'scheduled' ? 'amber' : 'gray'}>{item.status}</StatusPill>,
          item.deliveryRate ? `${item.deliveryRate}%` : '—',
        ])}
      />
    </CrudPage>
  )
}

function AdvertisementsPage({ data }: { data: AdminData }) {
  return (
    <CrudPage title="Advertisements" description="Manage advertiser campaigns, placement, budget, and spend." cta="New Ad" form={<AdvertisementForm />}>
      <DataTable
        columns={['Campaign', 'Placement', 'Budget', 'Spent', 'Status']}
        rows={data.ads.map((ad) => [
          ad.campaign,
          ad.placement,
          money(ad.budget),
          money(ad.spent),
          <StatusPill key={ad.id} tone={ad.status === 'running' ? 'green' : ad.status === 'paused' ? 'amber' : 'gray'}>{ad.status}</StatusPill>,
        ])}
      />
    </CrudPage>
  )
}

function SettingsPage() {
  const [settings, setSettings] = useState({
    defaultLanguage: 'Telugu',
    moderationMode: 'Strict',
    storySla: '15 minutes',
    breakingThrottle: '3 per hour',
    cacheTtl: '10 minutes',
    auditRetention: '365 days',
  })

  return (
    <div className="space-y-6">
      <div className="flex items-start justify-between gap-4">
        <div>
          <h2 className="text-2xl font-black tracking-tight">Platform Settings</h2>
          <p className="mt-1 text-[#6B6963]">Configure global platform behaviour and defaults.</p>
        </div>
        <button
          onClick={() => useToast().success('Settings saved successfully')}
          className="rounded-2xl bg-[#C0392B] px-5 py-2.5 text-sm font-black text-white shadow-sm"
        >
          Save changes
        </button>
      </div>
      <div className="grid gap-4 md:grid-cols-2 xl:grid-cols-3">
        {Object.entries(settings).map(([key, value]) => (
          <div key={key} className="rounded-2xl border border-[#E4E2DC] bg-white p-5 shadow-sm">
            <p className="text-sm font-semibold text-[#6B6963] capitalize">{key.replace(/([A-Z])/g, ' $1')}</p>
            <input
              value={value}
              onChange={(e) => setSettings((s) => ({ ...s, [key]: e.target.value }))}
              className="mt-2 w-full border-b border-[#E4E2DC] bg-transparent py-1 text-xl font-black outline-none focus:border-[#C0392B]"
            />
          </div>
        ))}
      </div>
    </div>
  )
}

function AuditLogsPage({ data }: { data: AdminData }) {
  return <AuditTable logs={data.audits} expanded />
}

// ─── Reusable Components ──────────────────────────────────────────────────────

function CrudPage({ title, description, cta, form, children }: { title: string; description: string; cta: string; form: React.ReactNode; children: React.ReactNode }) {
  const [open, setOpen] = useState(false)
  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-start justify-between gap-4">
        <div>
          <h2 className="text-2xl font-black tracking-tight">{title}</h2>
          <p className="mt-1 max-w-2xl text-[#6B6963]">{description}</p>
        </div>
        <button
          onClick={() => setOpen((v) => !v)}
          className="inline-flex items-center gap-2 rounded-2xl bg-[#C0392B] px-4 py-3 text-sm font-black text-white shadow-sm"
        >
          <Plus size={16} />
          {cta}
        </button>
      </div>
      {open ? <Panel title={cta}>{form}</Panel> : null}
      {children}
    </div>
  )
}

function MetricCard({ icon: Icon, label, value, helper }: { icon: React.ComponentType<{ size?: number; className?: string }>; label: string; value: string; helper: string }) {
  return (
    <div className="rounded-3xl border border-[#E4E2DC] bg-white p-5 shadow-sm">
      <div className="mb-4 flex items-center justify-between">
        <div className="flex size-11 items-center justify-center rounded-2xl bg-[#F9EBE9] text-[#C0392B]">
          <Icon size={22} />
        </div>
        <ChevronRight size={18} className="text-[#9C9A94]" />
      </div>
      <p className="text-sm font-semibold text-[#6B6963]">{label}</p>
      <p className="mt-1 text-3xl font-black tracking-tight">{value}</p>
      <p className="mt-2 text-xs font-semibold text-[#9C9A94]">{helper}</p>
    </div>
  )
}

function Panel({ title, action, children }: { title: string; action?: string; children: React.ReactNode }) {
  return (
    <section className="rounded-3xl border border-[#E4E2DC] bg-white p-5 shadow-sm">
      <div className="mb-5 flex items-center justify-between gap-4">
        <h2 className="text-lg font-black tracking-tight">{title}</h2>
        {action ? <span className="rounded-full bg-[#F7F6F3] px-3 py-1 text-xs font-bold text-[#6B6963]">{action}</span> : null}
      </div>
      {children}
    </section>
  )
}

function DataTable({ columns, rows }: { columns: string[]; rows: React.ReactNode[][] }) {
  if (rows.length === 0) {
    return (
      <div className="rounded-3xl border border-[#E4E2DC] bg-white py-16 text-center shadow-sm">
        <p className="text-sm font-semibold text-[#9C9A94]">No data yet</p>
      </div>
    )
  }
  return (
    <div className="overflow-hidden rounded-3xl border border-[#E4E2DC] bg-white shadow-sm">
      <div className="overflow-x-auto">
        <table className="w-full min-w-[760px] text-left text-sm">
          <thead className="bg-[#F7F6F3] text-xs font-black uppercase tracking-[0.14em] text-[#6B6963]">
            <tr>
              {columns.map((column) => (
                <th key={column} className="px-5 py-4">{column}</th>
              ))}
            </tr>
          </thead>
          <tbody className="divide-y divide-[#E4E2DC]">
            {rows.map((row, index) => (
              <tr key={index} className="hover:bg-[#F7F6F3]/70">
                {row.map((cell, cellIndex) => (
                  <td key={cellIndex} className="px-5 py-4 font-medium text-[#1A1A18]">{cell}</td>
                ))}
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  )
}

function StoriesTable({ stories }: { stories: Story[] }) {
  return (
    <Panel title="Stories">
      <DataTable
        columns={['Title', 'Category', 'Language', 'District', 'Reporter', 'Status', 'Views']}
        rows={stories.map((story) => [
          story.title,
          story.category,
          story.language,
          story.district,
          story.reporter,
          <StatusPill key={story.id} tone={story.status === 'published' ? 'green' : story.status === 'pending' ? 'amber' : story.status === 'rejected' ? 'red' : 'gray'}>{story.status}</StatusPill>,
          compact(story.views),
        ])}
      />
    </Panel>
  )
}

function AuditTable({ logs, expanded = false }: { logs: AdminData['audits']; expanded?: boolean }) {
  return (
    <Panel title={expanded ? 'Audit Logs' : 'Recent Audit Events'} action={expanded ? 'Immutable trail' : undefined}>
      <DataTable
        columns={['Actor', 'Action', 'Target', 'Time', 'Risk']}
        rows={logs.map((log) => [
          log.actor,
          log.action,
          log.target,
          log.createdAt,
          <StatusPill key={log.id} tone={log.risk === 'high' ? 'red' : log.risk === 'medium' ? 'amber' : 'green'}>{log.risk}</StatusPill>,
        ])}
      />
    </Panel>
  )
}

function StatusPill({ tone, children }: { tone: 'green' | 'amber' | 'red' | 'gray'; children: React.ReactNode }) {
  const styles = {
    green: 'bg-emerald-50 text-emerald-700',
    amber: 'bg-amber-50 text-amber-700',
    red: 'bg-red-50 text-red-700',
    gray: 'bg-stone-100 text-stone-600',
  }
  return <span className={clsx('rounded-full px-3 py-1 text-xs font-black capitalize', styles[tone])}>{children}</span>
}

function ChartBox({ children }: { children: React.ReactElement }) {
  return (
    <div className="h-80">
      <ResponsiveContainer width="100%" height="100%">{children}</ResponsiveContainer>
    </div>
  )
}

// ─── Forms ─────────────────────────────────────────────────────────────────────

const userSchema = z.object({ name: z.string().min(2), email: z.string().email(), district: z.string().min(1) })
const reporterSchema = z.object({ name: z.string().min(2), district: z.string().min(1), language: z.string().min(1) })
const editorSchema = z.object({ name: z.string().min(2), district: z.string().min(1) })
const storySchema = z.object({ title: z.string().min(8), category: z.string().min(1), language: z.string().min(1) })
const categorySchema = z.object({ name: z.string().min(2), slug: z.string().min(2), color: z.string().min(4) })
const languageSchema = z.object({ code: z.string().min(2), name: z.string().min(2), nativeName: z.string().min(1) })
const notificationSchema = z.object({ title: z.string().min(4), audience: z.string().min(2) })
const adSchema = z.object({ campaign: z.string().min(4), placement: z.string().min(2), budget: z.string().min(1) })

function UserForm() { return <ValidatedForm schema={userSchema} fields={['name', 'email', 'district']} submitLabel="Create user" /> }
function ReporterForm() { return <ValidatedForm schema={reporterSchema} fields={['name', 'district', 'language']} submitLabel="Add reporter" /> }
function EditorForm() { return <ValidatedForm schema={editorSchema} fields={['name', 'district']} submitLabel="Invite editor" /> }
function StoryForm() { return <ValidatedForm schema={storySchema} fields={['title', 'category', 'language']} submitLabel="Create story" /> }
function CategoryForm() { return <ValidatedForm schema={categorySchema} fields={['name', 'slug', 'color']} submitLabel="Save category" /> }
function LanguageForm() { return <ValidatedForm schema={languageSchema} fields={['code', 'name', 'nativeName']} submitLabel="Save language" /> }
function NotificationForm() { return <ValidatedForm schema={notificationSchema} fields={['title', 'audience']} submitLabel="Schedule push" /> }
function AdvertisementForm() { return <ValidatedForm schema={adSchema} fields={['campaign', 'placement', 'budget']} submitLabel="Create ad" /> }

function ValidatedForm({ schema, fields, submitLabel }: { schema: z.ZodType<Record<string, string>>; fields: string[]; submitLabel: string }) {
  const toast = useToast()
  const mutation = useMutation({
    mutationFn: async (values: Record<string, string>) => {
      // articles POST is the only wired-up endpoint
      if (fields.includes('title')) {
        await api.post('/articles', {
          title: values.title,
          excerpt: values.summary ?? values.title,
          content: values.title,
          categoryId: values.category,
          regionId: values.district,
        })
      } else if (fields.includes('name') && fields.includes('district') && !fields.includes('email')) {
        // reporter
        await api.post('/users', { name: values.name, district: values.district, language: values.language })
      } else if (fields.includes('email')) {
        await api.post('/users', values)
      } else if (fields.includes('campaign')) {
        await api.post('/ads', values)
      } else {
        await api.post(`/${fields[0]}s`, values)
      }
      return values
    },
    onSuccess: () => toast.success('Saved successfully'),
    onError: (error) => toast.error(getApiErrorMessage(error, "Couldn't save changes. Try again.")),
  })

  const { register, handleSubmit, formState: { errors }, reset } = useForm<Record<string, string>>({
    resolver: zodResolver(schema as z.ZodType<Record<string, string>, Record<string, string>>) as never,
  })

  return (
    <form
      className="grid gap-4 md:grid-cols-3"
      onSubmit={handleSubmit((values) => {
        mutation.mutate(values, { onSettled: () => reset() })
      })}
    >
      {fields.map((field) => (
        <label key={field} className="space-y-2">
          <span className="text-sm font-bold capitalize text-[#6B6963]">{field.replace(/([A-Z])/g, ' $1')}</span>
          <input
            {...register(field)}
            className="w-full rounded-2xl border border-[#E4E2DC] bg-white px-4 py-3 text-sm font-medium outline-none focus:border-[#C0392B] focus:ring-4 focus:ring-[#F9EBE9]"
            placeholder={`Enter ${field}`}
          />
          {errors[field] && <span className="text-xs font-bold text-[#C0392B]">{String(errors[field]?.message)}</span>}
        </label>
      ))}
      <div className="flex items-end">
        <button className="w-full rounded-2xl bg-[#C0392B] px-4 py-3 font-black text-white disabled:opacity-50" type="submit" disabled={mutation.isPending}>
          {mutation.isPending ? 'Saving…' : submitLabel}
        </button>
      </div>
    </form>
  )
}

function BarChartIcon(props: { size?: number; className?: string }) {
  return <BookOpen {...props} />
}

export default App
