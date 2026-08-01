import { describe, expect, it } from 'vitest'
import {
  articleToStory,
  categoryToCategory,
  compact,
  deriveAdminData,
  extractArray,
  money,
  notificationToCampaign,
  resultData,
  type AdminData,
} from '../../src/lib/adminData'

const seed: AdminData = {
  users: [],
  reporters: [],
  editors: [],
  stories: [{ id: 'seed', title: 'Seed story', category: 'Politics', language: 'Telugu', district: 'Guntur', reporter: 'A', status: 'draft', views: 0 }],
  categories: [{ id: 'seed-cat', name: 'Politics', slug: 'politics', color: '#C0392B', stories: 1 }],
  languages: [],
  ads: [],
  audits: [],
  notifications: [{ id: 'seed-n', title: 'Seed alert', audience: 'Readers', status: 'draft', deliveryRate: 0 }],
  analytics: [],
}

describe('extractArray', () => {
  it('reads nested API envelopes', () => {
    const data = { data: { articles: [{ id: 'a1', title: 'One' }] } }
    expect(extractArray(data, 'articles')).toHaveLength(1)
  })

  it('returns empty array for invalid payloads', () => {
    expect(extractArray(null)).toEqual([])
    expect(extractArray({ data: 'bad' }, 'articles')).toEqual([])
  })
})

describe('articleToStory', () => {
  it('maps backend article fields and whitelists status', () => {
    const story = articleToStory(
      {
        id: '42',
        title: 'Cabinet update',
        categoryName: 'Politics',
        regionName: 'Guntur',
        authorName: 'Ananya',
        status: 'published',
        viewCount: 1200,
        publishedAt: '2026-07-07',
      },
      0,
    )

    expect(story).toMatchObject({
      id: '42',
      title: 'Cabinet update',
      category: 'Politics',
      district: 'Guntur',
      reporter: 'Ananya',
      status: 'published',
      views: 1200,
      publishedAt: '2026-07-07',
    })
  })

  it('falls back to draft for unknown status', () => {
    const story = articleToStory({ status: 'mystery' }, 3)
    expect(story.status).toBe('draft')
    expect(story.id).toBe('api-story-3')
  })
})

describe('categoryToCategory', () => {
  it('lowercases slug and assigns fallback color', () => {
    const category = categoryToCategory({ name: 'Sports' }, 1)
    expect(category.slug).toBe('sports')
    expect(category.color).toBeTruthy()
  })
})

describe('notificationToCampaign', () => {
  it('maps notification payload', () => {
    const campaign = notificationToCampaign({ title: 'Evening digest', audience: 'All readers', deliveryRate: 98.2 }, 0)
    expect(campaign).toMatchObject({ title: 'Evening digest', audience: 'All readers', status: 'sent', deliveryRate: 98.2 })
  })
})

describe('deriveAdminData', () => {
  it('prefers API stories and categories when present', () => {
    const data = deriveAdminData(seed, {
      articles: { status: 'fulfilled', value: { data: { articles: [{ id: 'api-1', title: 'API story', status: 'pending' }] } } },
      categories: { status: 'fulfilled', value: { data: [{ id: 'c1', name: 'Business', slug: 'Business' }] } },
      analytics: { status: 'rejected', reason: new Error('down') },
      notifications: { status: 'fulfilled', value: { data: { notifications: [{ id: 'n1', title: 'Push alert' }] } } },
      me: { status: 'rejected', reason: new Error('down') },
    })

    expect(data.stories[0].title).toBe('API story')
    expect(data.categories[0].name).toBe('Business')
    expect(data.notifications[0].title).toBe('Push alert')
  })

  it('falls back to seed data when API arrays are empty', () => {
    const data = deriveAdminData(seed, {
      articles: { status: 'fulfilled', value: { data: { articles: [] } } },
      categories: { status: 'fulfilled', value: { data: [] } },
      analytics: { status: 'fulfilled', value: { data: {} } },
      notifications: { status: 'fulfilled', value: { data: { notifications: [] } } },
      me: { status: 'fulfilled', value: { data: {} } },
    })

    expect(data.stories[0].id).toBe('seed')
    expect(data.categories[0].id).toBe('seed-cat')
    expect(data.notifications[0].id).toBe('seed-n')
  })
})

describe('resultData', () => {
  it('unwraps fulfilled settled results', () => {
    expect(resultData({ status: 'fulfilled', value: { data: { ok: true } } })).toEqual({ ok: true })
    expect(resultData({ status: 'rejected', reason: new Error('fail') })).toBeUndefined()
  })
})

describe('format helpers', () => {
  it('formats compact numbers and INR money', () => {
    expect(compact(1_200_000)).toMatch(/12/i)
    expect(money(5000)).toContain('₹')
    expect(money(250_000)).toContain('₹')
  })
})
