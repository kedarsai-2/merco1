import { BadRequestException, NotFoundException } from '@nestjs/common';
import { ArticlesService } from './articles.service';
import { ArticleRecord } from './article.types';
import { ListArticlesQueryDto } from './dto/list-articles-query.dto';

// ─── Mocks ──────────────────────────────────────────────────────────────────

const createMockRepository = (overrides: Record<string, jest.Mock> = {}) => ({
  create: jest.fn(),
  findById: jest.fn(),
  findByIdRaw: jest.fn(),
  list: jest.fn(),
  update: jest.fn(),
  publish: jest.fn(),
  submitForReview: jest.fn(),
  approve: jest.fn(),
  reject: jest.fn(),
  requestChanges: jest.fn(),
  unpublish: jest.fn(),
  archive: jest.fn(),
  assignEditor: jest.fn(),
  setBreaking: jest.fn(),
  addCorrection: jest.fn(),
  logEditorialAction: jest.fn().mockResolvedValue({}),
  getEditorialLog: jest.fn(),
  getCorrectionHistory: jest.fn(),
  findDueScheduledArticles: jest.fn(),
  ...overrides,
});

const createMockSearchRepository = () => ({
  upsertArticleIndex: jest.fn(),
  removeArticleIndex: jest.fn(),
});

const createMockEventPublisher = () => ({
  publish: jest.fn(),
});

const createMockEventsClient = () => ({
  notifyPublished: jest.fn(),
});

// ─── Fixtures ───────────────────────────────────────────────────────────────

function makeArticle(overrides: Partial<ArticleRecord> = {}): ArticleRecord {
  return {
    id: '11111111-1111-1111-1111-111111111111',
    title: 'Sample Article',
    slug: 'sample-article-1',
    excerpt: 'An excerpt',
    content: 'Full content of the article that satisfies minimum length.',
    authorId: '22222222-2222-2222-2222-222222222222',
    publisherId: '33333333-3333-3333-3333-333333333333',
    regionId: '44444444-4444-4444-4444-444444444444',
    categoryId: '55555555-5555-5555-5555-555555555555',
    status: 'draft',
    breaking: false,
    featured: false,
    publishedAt: null,
    scheduledPublishAt: null,
    assignedEditorId: null,
    rejectedReason: null,
    changesRequestedReason: null,
    correctionCount: 0,
    createdAt: '2025-01-01T00:00:00.000Z',
    updatedAt: '2025-01-01T00:00:00.000Z',
    ...overrides,
  };
}

// ─── Suite ──────────────────────────────────────────────────────────────────

describe('ArticlesService', () => {
  let service: ArticlesService;
  let repo: ReturnType<typeof createMockRepository>;
  let search: ReturnType<typeof createMockSearchRepository>;
  let events: ReturnType<typeof createMockEventPublisher>;
  let eventsClient: ReturnType<typeof createMockEventsClient>;

  const ACTOR = 'actor-uuid';

  beforeEach(() => {
    jest.clearAllMocks();
    repo = createMockRepository();
    search = createMockSearchRepository();
    events = createMockEventPublisher();
    eventsClient = createMockEventsClient();
    service = new ArticlesService(
      repo as any,
      search as any,
      events as any,
      eventsClient as any,
    );
  });

  // ── list ──────────────────────────────────────────────────────────────────

  describe('list', () => {
    it('forwards languages, interests, and district filters to the repository', async () => {
      repo.list = jest.fn().mockResolvedValue({ articles: [makeArticle()], nextCursor: null });

      const query: ListArticlesQueryDto = {
        status: 'published',
        languages: ['en', 'te'],
        interests: ['politics', 'sports'],
        district: 'Guntur',
      } as ListArticlesQueryDto;

      const result = await service.list(query);

      expect(repo.list).toHaveBeenCalledWith({
        status: 'published',
        authorId: undefined,
        regionId: undefined,
        categoryId: undefined,
        languages: ['en', 'te'],
        interests: ['politics', 'sports'],
        district: 'Guntur',
        cursor: undefined,
        limit: 20,
      });
      expect(result.articles).toHaveLength(1);
    });

    it('defaults limit to 20', async () => {
      repo.list = jest.fn().mockResolvedValue({ articles: [], nextCursor: null });
      await service.list({} as ListArticlesQueryDto);
      expect(repo.list).toHaveBeenCalledWith(expect.objectContaining({ limit: 20 }));
    });

    it('parses a string limit into a number', async () => {
      repo.list = jest.fn().mockResolvedValue({ articles: [], nextCursor: null });
      await service.list({ limit: '5' } as unknown as ListArticlesQueryDto);
      expect(repo.list).toHaveBeenCalledWith(expect.objectContaining({ limit: 5 }));
    });
  });

  // ── submitForReview ───────────────────────────────────────────────────────

  describe('submitForReview', () => {
    it('transitions draft → pending_review', async () => {
      const draft = makeArticle({ status: 'draft' });
      const pending = makeArticle({ status: 'pending_review' });
      repo.findByIdRaw.mockResolvedValue(draft);
      repo.submitForReview.mockResolvedValue(pending);

      const result = await service.submitForReview(draft.id, ACTOR);

      expect(repo.submitForReview).toHaveBeenCalledWith(draft.id);
      expect(result.status).toBe('pending_review');
      expect(repo.logEditorialAction).toHaveBeenCalledWith(
        expect.objectContaining({ action: 'submit_review', fromStatus: 'draft', toStatus: 'pending_review' })
      );
    });

    it('transitions changes_requested → pending_review', async () => {
      const article = makeArticle({ status: 'changes_requested' });
      const pending = makeArticle({ status: 'pending_review' });
      repo.findByIdRaw.mockResolvedValue(article);
      repo.submitForReview.mockResolvedValue(pending);

      const result = await service.submitForReview(article.id, ACTOR);
      expect(result.status).toBe('pending_review');
    });

    it('throws 400 with /draft/ message when status is pending_review', async () => {
      repo.findByIdRaw.mockResolvedValue(makeArticle({ status: 'pending_review' }));
      await expect(service.submitForReview('id', ACTOR)).rejects.toThrow(BadRequestException);
      await expect(service.submitForReview('id', ACTOR)).rejects.toThrow(/draft/i);
    });

    it('throws 400 for archived articles', async () => {
      repo.findByIdRaw.mockResolvedValue(makeArticle({ status: 'archived' }));
      await expect(service.submitForReview('id', ACTOR)).rejects.toThrow(BadRequestException);
    });
  });

  // ── approve ───────────────────────────────────────────────────────────────

  describe('approve', () => {
    it('publishes immediately when no scheduledPublishAt is given', async () => {
      const pending = makeArticle({ status: 'pending_review' });
      const published = makeArticle({ status: 'published', publishedAt: new Date().toISOString() });
      repo.findByIdRaw.mockResolvedValue(pending);
      repo.approve.mockResolvedValue(published);

      const result = await service.approve(pending.id, {}, ACTOR);

      expect(repo.approve).toHaveBeenCalledWith(pending.id, null);
      expect(result.status).toBe('published');
      expect(eventsClient.notifyPublished).toHaveBeenCalledWith(published);
      expect(search.upsertArticleIndex).toHaveBeenCalled();
    });

    it('schedules when scheduledPublishAt is in the future', async () => {
      const future = new Date(Date.now() + 60_000).toISOString();
      const pending = makeArticle({ status: 'pending_review' });
      const scheduled = makeArticle({ status: 'scheduled', scheduledPublishAt: future });
      repo.findByIdRaw.mockResolvedValue(pending);
      repo.approve.mockResolvedValue(scheduled);

      const result = await service.approve(pending.id, { scheduledPublishAt: future }, ACTOR);

      expect(repo.approve).toHaveBeenCalledWith(pending.id, expect.any(Date));
      expect(result.status).toBe('scheduled');
      expect(eventsClient.notifyPublished).not.toHaveBeenCalled();
    });

    it('throws 400 when approving a draft (not in pending_review)', async () => {
      repo.findByIdRaw.mockResolvedValue(makeArticle({ status: 'draft' }));
      await expect(service.approve('id', {}, ACTOR)).rejects.toThrow(BadRequestException);
    });

    it('throws 404 when repository returns null (concurrent update)', async () => {
      repo.findByIdRaw.mockResolvedValue(makeArticle({ status: 'pending_review' }));
      repo.approve.mockResolvedValue(null);
      await expect(service.approve('id', {}, ACTOR)).rejects.toThrow(NotFoundException);
    });
  });

  // ── reject ────────────────────────────────────────────────────────────────

  describe('reject', () => {
    it('rejects a pending_review article and persists the reason', async () => {
      const pending = makeArticle({ status: 'pending_review' });
      const rejected = makeArticle({ status: 'rejected', rejectedReason: 'Factually incorrect.' });
      repo.findByIdRaw.mockResolvedValue(pending);
      repo.reject.mockResolvedValue(rejected);

      const result = await service.reject(pending.id, { reason: 'Factually incorrect.' }, ACTOR);

      expect(repo.reject).toHaveBeenCalledWith(pending.id, 'Factually incorrect.');
      expect(result.rejectedReason).toBe('Factually incorrect.');
      expect(repo.logEditorialAction).toHaveBeenCalledWith(
        expect.objectContaining({ action: 'reject', reason: 'Factually incorrect.' })
      );
    });

    it('throws 400 when article is not in pending_review', async () => {
      repo.findByIdRaw.mockResolvedValue(makeArticle({ status: 'draft' }));
      await expect(service.reject('id', { reason: 'not good' }, ACTOR)).rejects.toThrow(BadRequestException);
    });
  });

  // ── requestChanges ────────────────────────────────────────────────────────

  describe('requestChanges', () => {
    it('transitions pending_review → changes_requested with reason', async () => {
      const pending = makeArticle({ status: 'pending_review' });
      const changed = makeArticle({ status: 'changes_requested', changesRequestedReason: 'Needs more detail.' });
      repo.findByIdRaw.mockResolvedValue(pending);
      repo.requestChanges.mockResolvedValue(changed);

      const result = await service.requestChanges(pending.id, { reason: 'Needs more detail.' }, ACTOR);

      expect(result.status).toBe('changes_requested');
      expect(repo.logEditorialAction).toHaveBeenCalledWith(
        expect.objectContaining({ action: 'request_changes', reason: 'Needs more detail.' })
      );
    });

    it('throws 400 when not in pending_review', async () => {
      repo.findByIdRaw.mockResolvedValue(makeArticle({ status: 'published' }));
      await expect(service.requestChanges('id', { reason: 'x'.repeat(10) }, ACTOR)).rejects.toThrow(BadRequestException);
    });
  });

  // ── publish ───────────────────────────────────────────────────────────────

  describe('publish (direct)', () => {
    it('publishes from pending_review directly', async () => {
      const pending = makeArticle({ status: 'pending_review' });
      const published = makeArticle({ status: 'published' });
      repo.findByIdRaw.mockResolvedValue(pending);
      repo.publish.mockResolvedValue(published);

      const result = await service.publish(pending.id, ACTOR);
      expect(result.status).toBe('published');
      expect(eventsClient.notifyPublished).toHaveBeenCalledWith(published);
    });

    it('throws 400 when already published', async () => {
      repo.findByIdRaw.mockResolvedValue(makeArticle({ status: 'published' }));
      await expect(service.publish('id', ACTOR)).rejects.toThrow(BadRequestException);
      await expect(service.publish('id', ACTOR)).rejects.toThrow(/already published/i);
    });
  });

  // ── unpublish ─────────────────────────────────────────────────────────────

  describe('unpublish', () => {
    it('transitions published → unpublished and removes search index', async () => {
      const published = makeArticle({ status: 'published' });
      const unpublished = makeArticle({ status: 'unpublished' });
      repo.findByIdRaw.mockResolvedValue(published);
      repo.unpublish.mockResolvedValue(unpublished);

      const result = await service.unpublish(published.id, ACTOR);

      expect(result.status).toBe('unpublished');
      expect(search.removeArticleIndex).toHaveBeenCalledWith(published.id);
      expect(repo.logEditorialAction).toHaveBeenCalledWith(
        expect.objectContaining({ action: 'unpublish', fromStatus: 'published', toStatus: 'unpublished' })
      );
    });

    it('throws 400 when article is not published', async () => {
      repo.findByIdRaw.mockResolvedValue(makeArticle({ status: 'draft' }));
      await expect(service.unpublish('id', ACTOR)).rejects.toThrow(BadRequestException);
    });
  });

  // ── archive ───────────────────────────────────────────────────────────────

  describe('archive', () => {
    it('archives a published article', async () => {
      const published = makeArticle({ status: 'published' });
      const archived = makeArticle({ status: 'archived' });
      repo.findByIdRaw.mockResolvedValue(published);
      repo.archive.mockResolvedValue(archived);

      const result = await service.archive(published.id, ACTOR);

      expect(result.status).toBe('archived');
      expect(search.removeArticleIndex).toHaveBeenCalledWith(published.id);
    });

    it('archives an unpublished article', async () => {
      const unpublished = makeArticle({ status: 'unpublished' });
      const archived = makeArticle({ status: 'archived' });
      repo.findByIdRaw.mockResolvedValue(unpublished);
      repo.archive.mockResolvedValue(archived);

      await service.archive(unpublished.id, ACTOR);
      expect(repo.archive).toHaveBeenCalledWith(unpublished.id);
    });

    it('throws 400 when article is a draft', async () => {
      repo.findByIdRaw.mockResolvedValue(makeArticle({ status: 'draft' }));
      await expect(service.archive('id', ACTOR)).rejects.toThrow(BadRequestException);
    });
  });

  // ── assignEditor ──────────────────────────────────────────────────────────

  describe('assignEditor', () => {
    it('assigns an editor and logs the action', async () => {
      const editorId = 'editor-uuid';
      const article = makeArticle({ status: 'pending_review', assignedEditorId: editorId });
      repo.assignEditor.mockResolvedValue(article);

      const result = await service.assignEditor('id', { editorId }, ACTOR);

      expect(repo.assignEditor).toHaveBeenCalledWith('id', editorId);
      expect(result.assignedEditorId).toBe(editorId);
      expect(repo.logEditorialAction).toHaveBeenCalledWith(
        expect.objectContaining({ action: 'assign_editor', metadata: { editorId } })
      );
    });

    it('throws 404 when article not found', async () => {
      repo.assignEditor.mockResolvedValue(null);
      await expect(service.assignEditor('id', { editorId: 'e' }, ACTOR)).rejects.toThrow(NotFoundException);
    });
  });

  // ── setBreaking ───────────────────────────────────────────────────────────

  describe('setBreaking', () => {
    it('enables breaking flag and re-fires notification', async () => {
      const article = makeArticle({ status: 'published', breaking: true });
      repo.setBreaking.mockResolvedValue(article);

      await service.setBreaking('id', { breaking: true }, ACTOR);

      expect(repo.setBreaking).toHaveBeenCalledWith('id', true);
      expect(eventsClient.notifyPublished).toHaveBeenCalledWith(article);
    });

    it('disables breaking flag without re-firing notification', async () => {
      const article = makeArticle({ status: 'published', breaking: false });
      repo.setBreaking.mockResolvedValue(article);

      await service.setBreaking('id', { breaking: false }, ACTOR);

      expect(eventsClient.notifyPublished).not.toHaveBeenCalled();
    });

    it('throws 404 when article not found or not published', async () => {
      repo.setBreaking.mockResolvedValue(null);
      await expect(service.setBreaking('id', { breaking: true }, ACTOR)).rejects.toThrow(NotFoundException);
    });
  });

  // ── addCorrection ─────────────────────────────────────────────────────────

  describe('addCorrection', () => {
    it('applies correction and re-indexes search', async () => {
      const article = makeArticle({ status: 'published', correctionCount: 1 });
      const correction = {
        id: 'c1',
        articleId: article.id,
        editorId: ACTOR,
        summary: 'Fixed a factual error in paragraph 3.',
        correctionType: 'factual' as const,
        previousTitle: null,
        previousExcerpt: null,
        previousContent: 'Old content',
        correctedAt: new Date().toISOString(),
      };
      repo.addCorrection.mockResolvedValue({ article, correction });

      const result = await service.addCorrection(
        article.id,
        { summary: 'Fixed a factual error in paragraph 3.', correctionType: 'factual', content: 'New content that is long enough to pass validation.' },
        ACTOR
      );

      expect(result.correction.correctionType).toBe('factual');
      expect(search.upsertArticleIndex).toHaveBeenCalled();
      expect(repo.logEditorialAction).toHaveBeenCalledWith(
        expect.objectContaining({ action: 'add_correction' })
      );
    });

    it('throws 404 when article not found or not published', async () => {
      repo.addCorrection.mockResolvedValue(null);
      await expect(
        service.addCorrection('id', { summary: 'x'.repeat(10), correctionType: 'typo' }, ACTOR)
      ).rejects.toThrow(NotFoundException);
    });
  });

  // ── publishDueScheduled ───────────────────────────────────────────────────

  describe('publishDueScheduled', () => {
    it('publishes all due articles and returns count', async () => {
      const due = [makeArticle({ status: 'scheduled' }), makeArticle({ id: 'aaa', status: 'scheduled' })];
      const published = makeArticle({ status: 'published' });
      repo.findDueScheduledArticles.mockResolvedValue(due);
      repo.publish.mockResolvedValue(published);
      search.upsertArticleIndex.mockResolvedValue(undefined);

      const count = await service.publishDueScheduled();

      expect(count).toBe(2);
      expect(repo.publish).toHaveBeenCalledTimes(2);
      expect(eventsClient.notifyPublished).toHaveBeenCalledTimes(2);
    });

    it('skips articles whose publish returns null (deleted concurrently)', async () => {
      repo.findDueScheduledArticles.mockResolvedValue([makeArticle({ status: 'scheduled' })]);
      repo.publish.mockResolvedValue(null);

      const count = await service.publishDueScheduled();
      expect(count).toBe(0);
    });

    it('continues past errors and counts successes only', async () => {
      const due = [makeArticle({ status: 'scheduled' }), makeArticle({ id: 'b', status: 'scheduled' })];
      repo.findDueScheduledArticles.mockResolvedValue(due);
      repo.publish
        .mockRejectedValueOnce(new Error('DB timeout'))
        .mockResolvedValueOnce(makeArticle({ status: 'published' }));
      search.upsertArticleIndex.mockResolvedValue(undefined);

      const count = await service.publishDueScheduled();
      expect(count).toBe(1);
    });

    it('returns 0 when nothing is due', async () => {
      repo.findDueScheduledArticles.mockResolvedValue([]);
      const count = await service.publishDueScheduled();
      expect(count).toBe(0);
    });
  });

  // ── update ────────────────────────────────────────────────────────────────

  describe('update', () => {
    it('reporters can update draft articles', async () => {
      const draft = makeArticle({ status: 'draft' });
      const updated = makeArticle({ title: 'Updated' });
      repo.findByIdRaw.mockResolvedValue(draft);
      repo.update.mockResolvedValue(updated);

      await service.update(draft.id, { title: 'Updated' }, ACTOR, false);
      expect(repo.update).toHaveBeenCalledWith(draft.id, { title: 'Updated' });
    });

    it('reporters cannot update pending_review articles', async () => {
      repo.findByIdRaw.mockResolvedValue(makeArticle({ status: 'pending_review' }));
      await expect(service.update('id', { title: 'x' }, ACTOR, false)).rejects.toThrow(BadRequestException);
    });

    it('editors can update pending_review articles', async () => {
      const pending = makeArticle({ status: 'pending_review' });
      repo.findByIdRaw.mockResolvedValue(pending);
      repo.update.mockResolvedValue(makeArticle({ title: 'Fixed' }));

      await service.update(pending.id, { title: 'Fixed' }, ACTOR, true);
      expect(repo.update).toHaveBeenCalled();
    });

    it('editors cannot update archived articles', async () => {
      repo.findByIdRaw.mockResolvedValue(makeArticle({ status: 'archived' }));
      await expect(service.update('id', { title: 'x' }, ACTOR, true)).rejects.toThrow(BadRequestException);
    });
  });
});
