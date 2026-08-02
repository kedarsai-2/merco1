import { BadRequestException, ForbiddenException } from '@nestjs/common';
import { ArticlesService } from './articles.service';
import { ArticleRecord, TrustData } from './article.types';

// ─── Mocks ──────────────────────────────────────────────────────────────────

function makeArticle(overrides: Partial<ArticleRecord> = {}): ArticleRecord {
  return {
    id: 'article-1',
    title: 'Sample',
    slug: 'sample-1',
    excerpt: null,
    content: 'x'.repeat(120),
    authorId: 'reporter-1',
    publisherId: 'pub-1',
    regionId: 'region-1',
    categoryId: 'cat-1',
    status: 'published',
    breaking: false,
    featured: false,
    publishedAt: new Date().toISOString(),
    scheduledPublishAt: null,
    assignedEditorId: null,
    rejectedReason: null,
    changesRequestedReason: null,
    correctionCount: 0,
    createdAt: new Date().toISOString(),
    updatedAt: new Date().toISOString(),
    ...overrides,
  };
}

function makeTrust(overrides: Partial<TrustData> = {}): TrustData {
  return {
    publisher: null,
    verificationState: 'UNVERIFIED',
    isDeveloping: false,
    isSponsored: false,
    sponsorDisclosure: null,
    sourceLinks: [],
    correctionCount: 0,
    verificationChangedAt: null,
    ...overrides,
  };
}

function buildService(repoOverrides: Record<string, jest.Mock> = {}) {
  const repository = {
    findById: jest.fn().mockResolvedValue(makeArticle()),
    findByIdRaw: jest.fn().mockResolvedValue(makeArticle()),
    findTrustData: jest.fn().mockResolvedValue(makeTrust()),
    updateVerificationState: jest.fn(),
    insertSourceLink: jest.fn(),
    deleteSourceLink: jest.fn(),
    logEditorialAction: jest.fn().mockResolvedValue({}),
    ...repoOverrides,
  } as unknown as any;

  const searchRepository = { upsertArticleIndex: jest.fn(), removeArticleIndex: jest.fn() } as any;
  const eventPublisher = { publish: jest.fn() } as any;
  const eventsClient = { notifyPublished: jest.fn() } as any;

  const service = new ArticlesService(repository, searchRepository, eventPublisher, eventsClient);
  return { service, repository };
}

const EDITOR = ['editor'];
const READER = ['user'];

describe('Trust Card authorization (service layer)', () => {
  it('getTrustData is readable without any role and returns trust data', async () => {
    const { service } = buildService();
    const trust = await service.getTrustData('article-1');
    expect(trust.verificationState).toBe('UNVERIFIED');
  });

  it('rejects verification change from a non-editor with ForbiddenException', async () => {
    const { service } = buildService();
    await expect(
      service.updateVerificationState('article-1', 'VERIFIED_SOURCE', 'user-1', READER, 'reason'),
    ).rejects.toBeInstanceOf(ForbiddenException);
  });

  it('allows an editor to change verification and returns updated trust', async () => {
    const updated = makeTrust({ verificationState: 'VERIFIED_SOURCE', verificationChangedAt: new Date().toISOString() });
    const { service, repository } = buildService({
      updateVerificationState: jest.fn().mockResolvedValue(updated),
    });
    const result = await service.updateVerificationState(
      'article-1',
      'VERIFIED_SOURCE',
      'editor-1',
      EDITOR,
      'confirmed with source',
    );
    expect(result.verificationState).toBe('VERIFIED_SOURCE');
    // The repository is responsible for atomically writing the audit row.
    expect(repository.updateVerificationState).toHaveBeenCalledWith(
      'article-1',
      'VERIFIED_SOURCE',
      'editor-1',
      'confirmed with source',
    );
  });

  it('rejects an unknown verification state with BadRequestException', async () => {
    const { service } = buildService();
    await expect(
      service.updateVerificationState('article-1', 'TOTALLY_TRUSTED', 'editor-1', EDITOR),
    ).rejects.toBeInstanceOf(BadRequestException);
  });

  it('rejects a source link URL without an http(s) scheme', async () => {
    const { service } = buildService();
    await expect(
      service.addSourceLink('article-1', { url: 'ftp://evil.example' }, 'editor-1', EDITOR),
    ).rejects.toBeInstanceOf(BadRequestException);
  });

  it('allows the article owner (reporter) to add a source link', async () => {
    const created = { id: 'link-1', url: 'https://gov.example', label: null, isPrimary: true, sortOrder: 0 };
    const { service } = buildService({
      findByIdRaw: jest.fn().mockResolvedValue(makeArticle({ authorId: 'reporter-1' })),
      insertSourceLink: jest.fn().mockResolvedValue(created),
    });
    const result = await service.addSourceLink(
      'article-1',
      { url: 'https://gov.example', isPrimary: true },
      'reporter-1',
      READER,
    );
    expect(result.id).toBe('link-1');
  });

  it('forbids a non-owner reporter from adding a source link', async () => {
    const { service } = buildService({
      findByIdRaw: jest.fn().mockResolvedValue(makeArticle({ authorId: 'someone-else' })),
    });
    await expect(
      service.addSourceLink('article-1', { url: 'https://gov.example' }, 'reporter-1', READER),
    ).rejects.toBeInstanceOf(ForbiddenException);
  });
});
