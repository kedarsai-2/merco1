import {
  BadRequestException,
  Inject,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { EVENT_PUBLISHER } from '../events/events.constants';
import { EventPublisher } from '../events/event-publisher.interface';
import { CreateArticleDto } from './dto/create-article.dto';
import { ListArticlesQueryDto } from './dto/list-articles-query.dto';
import { UpdateArticleDto } from './dto/update-article.dto';
import { ApproveArticleDto } from './dto/approve-article.dto';
import { RejectArticleDto } from './dto/reject-article.dto';
import { RequestChangesDto } from './dto/request-changes.dto';
import { AddCorrectionDto } from './dto/add-correction.dto';
import { SetBreakingDto } from './dto/set-breaking.dto';
import { AssignEditorDto } from './dto/assign-editor.dto';
import { ArticlesRepository } from './articles.repository';
import { SearchRepository } from '../search/search.repository';
import {
  ALLOWED_TRANSITIONS,
  ArticleRecord,
  ArticleStatus,
  CorrectionRecord,
  EditorialLogRecord,
  TrustData,
  SourceLink,
  VerificationState,
  VERIFICATION_STATES,
  LocalImpact,
} from './article.types';
import { ForbiddenException } from '@nestjs/common';
import { ArticleEventsClient } from './article-events.client';

@Injectable()
export class ArticlesService {
  constructor(
    private readonly articlesRepository: ArticlesRepository,
    private readonly searchRepository: SearchRepository,
    @Inject(EVENT_PUBLISHER) private readonly eventPublisher: EventPublisher,
    private readonly articleEventsClient: ArticleEventsClient,
  ) {}

  async create(payload: CreateArticleDto): Promise<ArticleRecord> {
    const slug = this.toSlug(payload.title);
    const article = await this.articlesRepository.create(payload, slug);
    await this.searchRepository.upsertArticleIndex(article.id, article.title, article.content);
    await this.eventPublisher.publish({
      name: 'article.created',
      payload: { articleId: article.id, status: article.status },
      occurredAt: new Date().toISOString(),
    });
    return article;
  }

  async findById(id: string, likedByUserId?: string): Promise<ArticleRecord> {
    const article = await this.articlesRepository.findById(id, likedByUserId);
    if (!article) throw new NotFoundException(`Article ${id} not found`);
    return article;
  }

  async findByIdRaw(id: string): Promise<ArticleRecord> {
    const article = await this.articlesRepository.findByIdRaw(id);
    if (!article) throw new NotFoundException(`Article ${id} not found`);
    return article;
  }

  async list(query: ListArticlesQueryDto, likedByUserId?: string): Promise<{ articles: ArticleRecord[]; nextCursor: string | null }> {
    return this.articlesRepository.list({
      status: query.status as ArticleStatus | undefined,
      authorId: query.authorId,
      regionId: query.regionId,
      categoryId: query.categoryId,
      categorySlug: query.categorySlug,
      zodiacSign: query.zodiacSign,
      languages: query.languages,
      interests: query.interests,
      district: query.district,
      cursor: query.cursor,
      limit: query.limit ? Number(query.limit) : 20,
      likedByUserId,
    });
  }

  async update(id: string, payload: UpdateArticleDto, actorId: string, isEditor = false): Promise<ArticleRecord> {
    const current = await this.findByIdRaw(id);
    const TERMINAL = ['archived', 'rejected'];
    const REPORTER_EDITABLE = ['draft', 'changes_requested'];
    if (!isEditor && !REPORTER_EDITABLE.includes(current.status)) {
      throw new BadRequestException(
        `Article ${id} can only be edited in draft or changes_requested status (currently: ${current.status})`
      );
    }
    if (isEditor && TERMINAL.includes(current.status)) {
      throw new BadRequestException(
        `Article ${id} cannot be edited in ${current.status} status`
      );
    }

    const article = await this.articlesRepository.update(id, payload);
    if (!article) throw new NotFoundException(`Article ${id} not found`);

    if (payload.title !== undefined || payload.content !== undefined) {
      await this.searchRepository.upsertArticleIndex(id, article.title, article.content);
    }

    await this.eventPublisher.publish({
      name: 'article.updated',
      payload: { articleId: article.id, status: article.status },
      occurredAt: new Date().toISOString(),
    });

    await this.articlesRepository.logEditorialAction({
      articleId: id,
      actorId,
      action: 'update',
      fromStatus: current.status,
      toStatus: article.status,
    });

    return article;
  }

  async submitForReview(id: string, actorId: string): Promise<ArticleRecord> {
    const current = await this.findByIdRaw(id);
    if (!ALLOWED_TRANSITIONS[current.status]?.includes('pending_review')) {
      throw new BadRequestException(
        `Article ${id} must be in 'draft' or 'changes_requested' status to submit for review (currently: ${current.status})`
      );
    }

    const submitted = await this.articlesRepository.submitForReview(id);
    if (!submitted) throw new NotFoundException(`Article ${id} not found`);

    await this.eventPublisher.publish({
      name: 'article.submitted_for_review',
      payload: { articleId: submitted.id, status: submitted.status },
      occurredAt: new Date().toISOString(),
    });

    await this.articlesRepository.logEditorialAction({
      articleId: id,
      actorId,
      action: 'submit_review',
      fromStatus: current.status,
      toStatus: 'pending_review',
    });

    return submitted;
  }

  async approve(id: string, dto: ApproveArticleDto, actorId: string): Promise<ArticleRecord> {
    const current = await this.findByIdRaw(id);
    const scheduledAt = dto.scheduledPublishAt ? new Date(dto.scheduledPublishAt) : null;
    const willSchedule = scheduledAt && scheduledAt > new Date();
    const toStatus: ArticleStatus = willSchedule ? 'scheduled' : 'published';

    this.assertTransition(current.status, toStatus, id);

    const article = await this.articlesRepository.approve(id, scheduledAt);
    if (!article) throw new NotFoundException(`Article ${id} not found or not in pending_review`);

    await this.articlesRepository.logEditorialAction({
      articleId: id,
      actorId,
      action: 'approve',
      fromStatus: current.status,
      toStatus,
      metadata: scheduledAt ? { scheduledPublishAt: scheduledAt.toISOString() } : {},
    });

    await this.eventPublisher.publish({
      name: willSchedule ? 'article.scheduled' : 'article.published',
      payload: { articleId: article.id, status: article.status },
      occurredAt: new Date().toISOString(),
    });

    if (!willSchedule) {
      void this.articleEventsClient.notifyPublished(article);
    }

    if (!willSchedule) {
      await this.searchRepository.upsertArticleIndex(id, article.title, article.content);
    }

    return article;
  }

  async reject(id: string, dto: RejectArticleDto, actorId: string): Promise<ArticleRecord> {
    const current = await this.findByIdRaw(id);
    this.assertTransition(current.status, 'rejected', id);

    const article = await this.articlesRepository.reject(id, dto.reason);
    if (!article) throw new NotFoundException(`Article ${id} not found or not in pending_review`);

    await this.articlesRepository.logEditorialAction({
      articleId: id,
      actorId,
      action: 'reject',
      fromStatus: current.status,
      toStatus: 'rejected',
      reason: dto.reason,
    });

    await this.eventPublisher.publish({
      name: 'article.rejected',
      payload: { articleId: article.id, reason: dto.reason },
      occurredAt: new Date().toISOString(),
    });

    return article;
  }

  async requestChanges(id: string, dto: RequestChangesDto, actorId: string): Promise<ArticleRecord> {
    const current = await this.findByIdRaw(id);
    this.assertTransition(current.status, 'changes_requested', id);

    const article = await this.articlesRepository.requestChanges(id, dto.reason);
    if (!article) throw new NotFoundException(`Article ${id} not found or not in pending_review`);

    await this.articlesRepository.logEditorialAction({
      articleId: id,
      actorId,
      action: 'request_changes',
      fromStatus: current.status,
      toStatus: 'changes_requested',
      reason: dto.reason,
    });

    await this.eventPublisher.publish({
      name: 'article.changes_requested',
      payload: { articleId: article.id, reason: dto.reason },
      occurredAt: new Date().toISOString(),
    });

    return article;
  }

  /**
   * Direct publish — used by editors bypassing the approve flow, or retro-publishing
   * an already-approved/scheduled article immediately. Not for reporters.
   */
  async publish(id: string, actorId: string): Promise<ArticleRecord> {
    const current = await this.findByIdRaw(id);
    if (current.status === 'published') {
      throw new BadRequestException(`Article ${id} is already published`);
    }

    const published = await this.articlesRepository.publish(id);
    if (!published) throw new NotFoundException(`Article ${id} not found`);

    await this.searchRepository.upsertArticleIndex(id, published.title, published.content);

    await this.articlesRepository.logEditorialAction({
      articleId: id,
      actorId,
      action: 'publish',
      fromStatus: current.status,
      toStatus: 'published',
    });

    await this.eventPublisher.publish({
      name: 'article.published',
      payload: { articleId: published.id, status: published.status },
      occurredAt: new Date().toISOString(),
    });

    void this.articleEventsClient.notifyPublished(published);

    return published;
  }

  async unpublish(id: string, actorId: string): Promise<ArticleRecord> {
    const current = await this.findByIdRaw(id);
    this.assertTransition(current.status, 'unpublished', id);

    const article = await this.articlesRepository.unpublish(id);
    if (!article) throw new NotFoundException(`Article ${id} not found or not published`);

    await this.articlesRepository.logEditorialAction({
      articleId: id,
      actorId,
      action: 'unpublish',
      fromStatus: current.status,
      toStatus: 'unpublished',
    });

    await this.eventPublisher.publish({
      name: 'article.unpublished',
      payload: { articleId: article.id },
      occurredAt: new Date().toISOString(),
    });

    // Remove from search index so readers can't find it via search
    await this.searchRepository.removeArticleIndex(id);

    return article;
  }

  async archive(id: string, actorId: string): Promise<ArticleRecord> {
    const current = await this.findByIdRaw(id);
    this.assertTransition(current.status, 'archived', id);

    const article = await this.articlesRepository.archive(id);
    if (!article) throw new NotFoundException(`Article ${id} not found or not archivable`);

    await this.articlesRepository.logEditorialAction({
      articleId: id,
      actorId,
      action: 'archive',
      fromStatus: current.status,
      toStatus: 'archived',
    });

    await this.eventPublisher.publish({
      name: 'article.archived',
      payload: { articleId: article.id },
      occurredAt: new Date().toISOString(),
    });

    await this.searchRepository.removeArticleIndex(id);

    return article;
  }

  async assignEditor(id: string, dto: AssignEditorDto, actorId: string): Promise<ArticleRecord> {
    const article = await this.articlesRepository.assignEditor(id, dto.editorId);
    if (!article) throw new NotFoundException(`Article ${id} not found`);

    await this.articlesRepository.logEditorialAction({
      articleId: id,
      actorId,
      action: 'assign_editor',
      metadata: { editorId: dto.editorId },
    });

    return article;
  }

  async setBreaking(id: string, dto: SetBreakingDto, actorId: string): Promise<ArticleRecord> {
    const article = await this.articlesRepository.setBreaking(id, dto.breaking);
    if (!article) throw new NotFoundException(`Article ${id} not found or not published`);

    await this.articlesRepository.logEditorialAction({
      articleId: id,
      actorId,
      action: 'set_breaking',
      metadata: { breaking: dto.breaking },
    });

    if (dto.breaking) {
      await this.articleEventsClient.notifyPublished(article);
    }

    return article;
  }

  async addCorrection(id: string, dto: AddCorrectionDto, actorId: string): Promise<{ article: ArticleRecord; correction: CorrectionRecord }> {
    const result = await this.articlesRepository.addCorrection(
      id,
      actorId,
      dto.summary,
      dto.correctionType,
      { title: dto.title, excerpt: dto.excerpt, content: dto.content }
    );
    if (!result) throw new NotFoundException(`Article ${id} not found or not published`);

    await this.articlesRepository.logEditorialAction({
      articleId: id,
      actorId,
      action: 'add_correction',
      metadata: { correctionType: dto.correctionType, summary: dto.summary },
    });

    if (dto.title !== undefined || dto.content !== undefined) {
      await this.searchRepository.upsertArticleIndex(id, result.article.title, result.article.content);
    }

    await this.eventPublisher.publish({
      name: 'article.corrected',
      payload: { articleId: id, correctionType: dto.correctionType },
      occurredAt: new Date().toISOString(),
    });

    return result;
  }

  async getEditorialLog(id: string): Promise<EditorialLogRecord[]> {
    await this.findByIdRaw(id);
    return this.articlesRepository.getEditorialLog(id);
  }

  async getCorrectionHistory(id: string): Promise<CorrectionRecord[]> {
    await this.findByIdRaw(id);
    return this.articlesRepository.getCorrectionHistory(id);
  }

  async getRelatedArticles(id: string, likedByUserId?: string): Promise<ArticleRecord[]> {
    return this.articlesRepository.findRelated(id, likedByUserId);
  }

  // ─── Trust Card ─────────────────────────────────────────────────────────────

  private static isEditorRole(roles: string[]): boolean {
    return roles.some((r) => ['editor', 'admin', 'super_admin'].includes(r));
  }

  /** Public read of a story's trust data. */
  async getTrustData(articleId: string): Promise<TrustData> {
    await this.findById(articleId);
    return this.articlesRepository.findTrustData(articleId);
  }

  /**
   * Editor/admin only. Changes verification_state and writes an audit row.
   * Verification is an editorial judgment — never derived from data.
   */
  async updateVerificationState(
    articleId: string,
    state: string,
    actorId: string,
    roles: string[],
    reason?: string | null
  ): Promise<TrustData> {
    if (!ArticlesService.isEditorRole(roles)) {
      throw new ForbiddenException('Only editors may change verification state');
    }
    if (!VERIFICATION_STATES.includes(state as VerificationState)) {
      throw new BadRequestException(`Invalid verification state: ${state}`);
    }
    await this.findByIdRaw(articleId);
    const trust = await this.articlesRepository.updateVerificationState(
      articleId,
      state as VerificationState,
      actorId,
      reason
    );
    if (!trust) throw new NotFoundException(`Article ${articleId} not found`);
    return trust;
  }

  private async assertCanEditTrust(articleId: string, actorId: string, roles: string[]): Promise<void> {
    if (ArticlesService.isEditorRole(roles)) return;
    const article = await this.findByIdRaw(articleId);
    if (article.authorId !== actorId) {
      throw new ForbiddenException('You can only manage source links on your own articles');
    }
  }

  async addSourceLink(
    articleId: string,
    link: { url: string; label?: string | null; isPrimary?: boolean; sortOrder?: number },
    actorId: string,
    roles: string[]
  ): Promise<SourceLink> {
    if (!/^https?:\/\//i.test(link.url)) {
      throw new BadRequestException('Source URL must start with http:// or https://');
    }
    await this.assertCanEditTrust(articleId, actorId, roles);
    const created = await this.articlesRepository.insertSourceLink(articleId, link);
    await this.articlesRepository.logEditorialAction({
      articleId,
      actorId,
      action: 'add_source_link',
      metadata: { url: link.url, isPrimary: link.isPrimary ?? false },
    });
    return created;
  }

  async deleteSourceLink(linkId: string, articleId: string, actorId: string, roles: string[]): Promise<void> {
    await this.assertCanEditTrust(articleId, actorId, roles);
    const removed = await this.articlesRepository.deleteSourceLink(linkId, articleId);
    if (!removed) throw new NotFoundException(`Source link ${linkId} not found`);
    await this.articlesRepository.logEditorialAction({
      articleId,
      actorId,
      action: 'delete_source_link',
      metadata: { linkId },
    });
  }

  // ─── Local Impact (read side lives here; write side in LocalImpactsService) ──

  /** Public read of active local impacts for a story. */
  async getLocalImpacts(articleId: string): Promise<LocalImpact[]> {
    await this.findById(articleId);
    return this.articlesRepository.findLocalImpacts(articleId, { includeExpired: false });
  }

  /** Called by SchedulerService — publishes all overdue scheduled articles. */
  async publishDueScheduled(): Promise<number> {
    const due = await this.articlesRepository.findDueScheduledArticles();
    let published = 0;
    for (const article of due) {
      try {
        const p = await this.articlesRepository.publish(article.id);
        if (!p) continue;

        await this.articlesRepository.logEditorialAction({
          articleId: article.id,
          actorId: 'scheduler',
          action: 'scheduled_publish',
          fromStatus: 'scheduled',
          toStatus: 'published',
        });

        await this.searchRepository.upsertArticleIndex(article.id, p.title, p.content);

        await this.eventPublisher.publish({
          name: 'article.published',
          payload: { articleId: p.id, status: p.status },
          occurredAt: new Date().toISOString(),
        });

        void this.articleEventsClient.notifyPublished(p);
        published++;
      } catch {
        // Log and continue — one failure must not block the rest
      }
    }
    return published;
  }

  private assertTransition(from: ArticleStatus, to: ArticleStatus, id: string): void {
    if (!ALLOWED_TRANSITIONS[from]?.includes(to)) {
      throw new BadRequestException(
        `Article ${id}: transition from '${from}' to '${to}' is not allowed`
      );
    }
  }

  private toSlug(value: string): string {
    return `${value
      .toLowerCase()
      .trim()
      .replace(/[^a-z0-9\s-]/g, '')
      .replace(/\s+/g, '-')
      .replace(/-+/g, '-')}-${Date.now()}`;
  }
}
