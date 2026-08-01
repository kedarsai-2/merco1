export type StoryStatus = 'pending' | 'in_review' | 'approved' | 'changes_requested' | 'scheduled' | 'published'
export type Priority = 'low' | 'medium' | 'high'

export type Story = {
  id: string
  title: string
  summary: string
  content: string
  category: string
  language: string
  district: string
  reporter: string
  status: StoryStatus
  priority: Priority
  submittedAt: string
  scheduledAt?: string
  score: number
  flags: string[]
  mediaIds: string[]
  featured: boolean
  breaking: boolean
  views: number
}

export function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === 'object' && value !== null
}

export function extractArray(data: unknown, key?: string): Record<string, unknown>[] {
  if (Array.isArray(data)) return data.filter(isRecord)
  if (isRecord(data)) {
    if (key && Array.isArray(data[key])) return data[key].filter(isRecord)
    if (Array.isArray(data.data)) return data.data.filter(isRecord)
    if (isRecord(data.data) && key && Array.isArray(data.data[key])) return data.data[key].filter(isRecord)
  }
  return []
}

export function articleToStory(item: Record<string, unknown>, index: number): Story {
  const backendStatus = String(item.status ?? 'draft')
  // Backend statuses: draft | pending_review | published | archived
  const status: StoryStatus =
    backendStatus === 'published'
      ? 'published'
      : backendStatus === 'archived'
        ? 'changes_requested'
        : backendStatus === 'pending_review'
          ? 'pending'
          : 'pending'
  return {
    id: String(item.id ?? `api-story-${index}`),
    title: String(item.title ?? 'Untitled story'),
    summary: String(item.excerpt ?? ''),
    content: String(item.content ?? ''),
    category: String(item.categoryName ?? item.categoryId ?? 'News'),
    language: String(item.language ?? 'Regional'),
    district: String(item.regionName ?? item.regionId ?? 'Unknown'),
    reporter: String(item.authorName ?? item.authorId ?? 'Reporter'),
    status,
    priority: item.breaking === true ? 'high' : 'medium',
    submittedAt: String(item.updatedAt ?? item.createdAt ?? ''),
    scheduledAt: item.scheduledAt ? String(item.scheduledAt) : undefined,
    score: Number(item.score ?? 86),
    flags: [],
    mediaIds: [],
    featured: item.featured === true,
    breaking: item.breaking === true,
    views: Number(item.views ?? 0),
  }
}

export function deriveEditorData<T extends { stories: Story[] }>(
  seed: T,
  articlesResult: PromiseSettledResult<{ data: unknown }>,
  _categoriesResult: PromiseSettledResult<{ data: unknown }>,
): T {
  const articles = articlesResult.status === 'fulfilled' ? extractArray(articlesResult.value.data, 'articles') : []
  const stories = articles.map((item, index) => articleToStory(item, index))
  const usingSeed = stories.length === 0
  const articlesFailed = articlesResult.status === 'rejected'
  return {
    ...seed,
    stories: stories.length ? stories : seed.stories,
    loadWarning:
      articlesFailed || usingSeed
        ? 'Could not reach the server. Showing demo data until the connection is restored.'
        : undefined,
  }
}

export function priorityRank(priority: Priority) {
  return priority === 'high' ? 3 : priority === 'medium' ? 2 : 1
}
