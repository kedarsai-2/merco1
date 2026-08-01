import { describe, expect, it } from 'vitest'
import {
  articleToStory,
  deriveEditorData,
  extractArray,
  priorityRank,
  type EditorData,
} from '../../src/lib/editorData'

const seed: EditorData = {
  stories: [
    {
      id: 'seed',
      title: 'Seed story',
      summary: 'Summary',
      content: 'Body',
      category: 'Politics',
      language: 'Telugu',
      district: 'Guntur',
      reporter: 'Ananya',
      status: 'pending',
      priority: 'medium',
      submittedAt: '2026-07-07',
      score: 80,
      flags: [],
      mediaIds: [],
      featured: false,
      breaking: false,
      views: 0,
    },
  ],
  media: [],
  reporters: [],
  moderation: [],
  performance: [],
}

describe('articleToStory', () => {
  it('maps published and archived backend statuses', () => {
    expect(articleToStory({ status: 'published' }, 0).status).toBe('published')
    expect(articleToStory({ status: 'archived' }, 0).status).toBe('changes_requested')
    expect(articleToStory({ status: 'draft' }, 0).status).toBe('pending')
  })

  it('marks breaking stories as high priority', () => {
    const story = articleToStory({ breaking: true, title: 'Alert' }, 0)
    expect(story.priority).toBe('high')
    expect(story.breaking).toBe(true)
  })
})

describe('deriveEditorData', () => {
  it('uses API stories when available', () => {
    const data = deriveEditorData(
      seed,
      { status: 'fulfilled', value: { data: { articles: [{ id: 'api-1', title: 'API story', status: 'draft' }] } } },
      { status: 'rejected', reason: new Error('down') },
    )
    expect(data.stories).toHaveLength(1)
    expect(data.stories[0].title).toBe('API story')
  })

  it('keeps seed stories when API returns empty', () => {
    const data = deriveEditorData(
      seed,
      { status: 'fulfilled', value: { data: { articles: [] } } },
      { status: 'fulfilled', value: { data: [] } },
    )
    expect(data.stories[0].id).toBe('seed')
  })
})

describe('extractArray', () => {
  it('extracts direct arrays and nested envelopes', () => {
    expect(extractArray([{ id: '1' }])).toHaveLength(1)
    expect(extractArray({ articles: [{ id: '2' }] }, 'articles')).toHaveLength(1)
    expect(extractArray({ data: [{ id: '3' }] })).toHaveLength(1)
  })
})

describe('priorityRank', () => {
  it('orders priorities for review queue sorting', () => {
    expect(priorityRank('high')).toBeGreaterThan(priorityRank('medium'))
    expect(priorityRank('medium')).toBeGreaterThan(priorityRank('low'))
  })
})
