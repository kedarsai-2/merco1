export type Role = 'user' | 'reporter' | 'editor' | 'admin'
export type StoryStatus = 'draft' | 'pending' | 'published' | 'rejected'

export type User = {
  id: string
  name: string
  email: string
  role: Role
  district: string
  status: 'active' | 'suspended'
  joinedAt: string
  reads: number
}

export type Reporter = {
  id: string
  name: string
  district: string
  language: string
  stories: number
  rating: number
  status: 'available' | 'assigned' | 'suspended'
}

export type Story = {
  id: string
  title: string
  category: string
  language: string
  district: string
  reporter: string
  status: StoryStatus
  views: number
  publishedAt?: string
}

export type Category = {
  id: string
  name: string
  slug: string
  color: string
  stories: number
}

export type Language = {
  code: string
  name: string
  nativeName: string
  active: boolean
  readers: number
}

export type Advertisement = {
  id: string
  campaign: string
  placement: string
  budget: number
  spent: number
  status: 'running' | 'paused' | 'completed'
}

export type AuditLog = {
  id: string
  actor: string
  action: string
  target: string
  createdAt: string
  risk: 'low' | 'medium' | 'high'
}

export type NotificationCampaign = {
  id: string
  title: string
  audience: string
  status: 'scheduled' | 'sent' | 'draft'
  deliveryRate: number
}

export type AnalyticsPoint = {
  day: string
  readers: number
  stories: number
  revenue: number
}

export type AdminData = {
  users: User[]
  reporters: Reporter[]
  editors: { id: string; name: string; district: string; status: string; joinedAt: string }[]
  stories: Story[]
  categories: Category[]
  languages: Language[]
  ads: Advertisement[]
  audits: AuditLog[]
  notifications: NotificationCampaign[]
  analytics: AnalyticsPoint[]
  loadWarning?: string
}

export function resultData(result: PromiseSettledResult<{ data: unknown }>) {
  return result.status === 'fulfilled' ? result.value.data : undefined
}

export function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === 'object' && value !== null
}

export function extractArray(data: unknown, key?: string): Record<string, unknown>[] {
  if (Array.isArray(data)) return data.filter(isRecord)
  if (isRecord(data)) {
    const direct = key ? data[key] : undefined
    if (Array.isArray(direct)) return direct.filter(isRecord)
    if (Array.isArray(data.data)) return data.data.filter(isRecord)
    if (isRecord(data.data) && key && Array.isArray(data.data[key])) return data.data[key].filter(isRecord)
  }
  return []
}

export function articleToStory(item: Record<string, unknown>, index: number): Story {
  const status = String(item.status ?? 'draft') as StoryStatus
  return {
    id: String(item.id ?? `api-story-${index}`),
    title: String(item.title ?? 'Untitled story'),
    category: String(item.categoryName ?? item.categoryId ?? 'News'),
    language: String(item.language ?? 'Regional'),
    district: String(item.regionName ?? item.regionId ?? 'Unknown'),
    reporter: String(item.authorName ?? item.authorId ?? 'Reporter'),
    status: ['draft', 'pending', 'published', 'rejected'].includes(status) ? status : 'draft',
    views: Number(item.views ?? item.viewCount ?? 0),
    publishedAt: item.publishedAt ? String(item.publishedAt) : undefined,
  }
}

export function categoryToCategory(item: Record<string, unknown>, index: number): Category {
  const colors = ['#C0392B', '#1A7F37', '#B9770E', '#2472C8', '#059669']
  return {
    id: String(item.id ?? `api-category-${index}`),
    name: String(item.name ?? 'Category'),
    slug: String(item.slug ?? item.name ?? 'category').toLowerCase(),
    color: String(item.color ?? colors[index % colors.length]),
    stories: Number(item.stories ?? item.count ?? 0),
  }
}

export function notificationToCampaign(item: Record<string, unknown>, index: number): NotificationCampaign {
  return {
    id: String(item.id ?? `api-notification-${index}`),
    title: String(item.title ?? 'Notification'),
    audience: String(item.audience ?? item.userId ?? 'Readers'),
    status: 'sent',
    deliveryRate: Number(item.deliveryRate ?? 0),
  }
}

export function deriveAdminData<T extends {
  stories: Story[]
  categories: Category[]
  notifications: NotificationCampaign[]
}>(
  seed: T,
  results: {
    articles: PromiseSettledResult<{ data: unknown }>
    categories: PromiseSettledResult<{ data: unknown }>
    analytics: PromiseSettledResult<{ data: unknown }>
    notifications: PromiseSettledResult<{ data: unknown }>
    me: PromiseSettledResult<{ data: unknown }>
  },
): T {
  const articles = resultData(results.articles)
  const categories = resultData(results.categories)
  const apiStories = extractArray(articles, 'articles').map((item, index) => articleToStory(item, index))
  const apiCategories = extractArray(categories).map((item, index) => categoryToCategory(item, index))
  const notificationCampaigns = extractArray(resultData(results.notifications), 'notifications').map(
    (item, index) => notificationToCampaign(item, index),
  )

  const apiFailures = [results.articles, results.categories, results.notifications].filter(
    (result) => result.status === 'rejected',
  ).length
  const usingSeedStories = apiStories.length === 0
  const usingSeedCategories = apiCategories.length === 0

  return {
    ...seed,
    stories: apiStories.length ? apiStories : seed.stories,
    categories: apiCategories.length ? apiCategories : seed.categories,
    notifications: notificationCampaigns.length ? notificationCampaigns : seed.notifications,
    loadWarning:
      apiFailures > 0 || usingSeedStories || usingSeedCategories
        ? 'Could not reach the server. Showing demo data until the connection is restored.'
        : undefined,
  }
}

export function compact(value: number) {
  return new Intl.NumberFormat('en-IN', { notation: 'compact', maximumFractionDigits: 1 }).format(value)
}

export function money(value: number) {
  if (value >= 100_000) return `₹${compact(value)}`
  return new Intl.NumberFormat('en-IN', { style: 'currency', currency: 'INR', maximumFractionDigits: 0 }).format(value)
}
