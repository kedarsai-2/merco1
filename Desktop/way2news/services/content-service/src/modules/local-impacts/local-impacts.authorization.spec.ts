import { BadRequestException, ForbiddenException } from '@nestjs/common';
import { LocalImpactsService } from './local-impacts.service';
import { LocalImpact } from '../articles/article.types';

function makeImpact(overrides: Partial<LocalImpact & { articleId: string; createdBy: string }> = {}) {
  return {
    id: 'impact-1',
    impactType: 'DEADLINE' as const,
    status: 'ANNOUNCED' as const,
    title: 'Water bill deadline',
    whoIsAffected: null,
    effectiveAt: null,
    deadlineAt: null,
    expiresAt: null,
    officialUrl: null,
    officialPhone: null,
    officialContactName: null,
    verifiedAt: new Date().toISOString(),
    locations: [],
    articleId: 'article-1',
    createdBy: 'reporter-1',
    ...overrides,
  };
}

function buildService(repoOverrides: Record<string, jest.Mock> = {}, articleAuthorId = 'reporter-1') {
  const repository = {
    findLocalImpactsPublic: jest.fn().mockResolvedValue([]),
    findRawById: jest.fn().mockResolvedValue(makeImpact()),
    create: jest.fn().mockResolvedValue(makeImpact()),
    update: jest.fn().mockResolvedValue(makeImpact()),
    delete: jest.fn().mockResolvedValue(true),
    ...repoOverrides,
  } as unknown as any;

  const articlesRepository = {
    findByIdRaw: jest.fn().mockResolvedValue({ id: 'article-1', authorId: articleAuthorId }),
  } as unknown as any;

  const service = new LocalImpactsService(repository, articlesRepository);
  return { service, repository, articlesRepository };
}

const EDITOR = ['editor'];
const READER = ['user'];

describe('Local Impact authorization & validation (service layer)', () => {
  it('lists active impacts without a role (public read)', async () => {
    const { service, repository } = buildService({
      findLocalImpactsPublic: jest.fn().mockResolvedValue([makeImpact()]),
    });
    const impacts = await service.listActive('article-1');
    expect(impacts).toHaveLength(1);
    // Public read path must use the expired-filtering query.
    expect(repository.findLocalImpactsPublic).toHaveBeenCalledWith('article-1');
  });

  it('rejects an invalid official_url scheme on create', async () => {
    const { service } = buildService();
    await expect(
      service.create(
        'article-1',
        { impactType: 'DEADLINE', title: 'X', officialUrl: 'javascript:alert(1)' } as any,
        'editor-1',
        EDITOR,
      ),
    ).rejects.toBeInstanceOf(BadRequestException);
  });

  it('rejects an official_phone containing letters/scripts', async () => {
    const { service } = buildService();
    await expect(
      service.create(
        'article-1',
        { impactType: 'DEADLINE', title: 'X', officialPhone: 'call-now' } as any,
        'editor-1',
        EDITOR,
      ),
    ).rejects.toBeInstanceOf(BadRequestException);
  });

  it('forbids a reporter creating an impact on an article they do not own', async () => {
    const { service } = buildService({}, 'someone-else');
    await expect(
      service.create('article-1', { impactType: 'DEADLINE', title: 'X' } as any, 'reporter-1', READER),
    ).rejects.toBeInstanceOf(ForbiddenException);
  });

  it('allows the owning reporter to create an impact', async () => {
    const { service } = buildService({}, 'reporter-1');
    const created = await service.create(
      'article-1',
      { impactType: 'DEADLINE', title: 'Water bill deadline' } as any,
      'reporter-1',
      READER,
    );
    expect(created.id).toBe('impact-1');
  });

  it('accepts a valid https official_url and digits-only phone', async () => {
    const { service } = buildService({}, 'reporter-1');
    await expect(
      service.create(
        'article-1',
        {
          impactType: 'GOVERNMENT_SERVICE',
          title: 'Passport office moved',
          officialUrl: 'https://passportindia.gov.in',
          officialPhone: '+91 40-1234-5678',
        } as any,
        'editor-1',
        EDITOR,
      ),
    ).resolves.toBeDefined();
  });
});
