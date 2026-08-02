import {
  BadRequestException,
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { ArticlesRepository } from '../articles/articles.repository';
import { LocalImpact } from '../articles/article.types';
import { CreateImpactInput, LocalImpactsRepository } from './local-impacts.repository';
import { CreateImpactDto } from './dto/create-impact.dto';
import { UpdateImpactDto } from './dto/update-impact.dto';

const PHONE_PATTERN = /^[0-9+\-()\s]{4,30}$/;

@Injectable()
export class LocalImpactsService {
  constructor(
    private readonly repository: LocalImpactsRepository,
    private readonly articlesRepository: ArticlesRepository,
  ) {}

  private static isEditorRole(roles: string[]): boolean {
    return roles.some((r) => ['editor', 'admin', 'super_admin'].includes(r));
  }

  private async assertCanEdit(articleId: string, actorId: string, roles: string[]): Promise<void> {
    if (LocalImpactsService.isEditorRole(roles)) return;
    const article = await this.articlesRepository.findByIdRaw(articleId);
    if (!article) throw new NotFoundException(`Article ${articleId} not found`);
    if (article.authorId !== actorId) {
      throw new ForbiddenException('You can only manage impacts on your own articles');
    }
  }

  private validateContact(dto: { officialUrl?: string; officialPhone?: string }): void {
    if (dto.officialUrl && !/^https?:\/\//i.test(dto.officialUrl)) {
      throw new BadRequestException('officialUrl must start with http:// or https://');
    }
    if (dto.officialPhone && !PHONE_PATTERN.test(dto.officialPhone)) {
      throw new BadRequestException(
        'officialPhone may contain only digits, spaces, +, -, and parentheses',
      );
    }
  }

  /** Public: active (non-expired) impacts only. */
  async listActive(articleId: string): Promise<LocalImpact[]> {
    return this.repository.findLocalImpactsPublic(articleId);
  }

  async create(
    articleId: string,
    dto: CreateImpactDto,
    actorId: string,
    roles: string[],
  ): Promise<LocalImpact> {
    await this.assertCanEdit(articleId, actorId, roles);
    this.validateContact(dto);

    const input: CreateImpactInput = {
      articleId,
      impactType: dto.impactType,
      status: dto.status,
      title: dto.title,
      whoIsAffected: dto.whoIsAffected ?? null,
      effectiveAt: dto.effectiveAt ?? null,
      deadlineAt: dto.deadlineAt ?? null,
      expiresAt: dto.expiresAt ?? null,
      officialUrl: dto.officialUrl ?? null,
      officialPhone: dto.officialPhone ?? null,
      officialContactName: dto.officialContactName ?? null,
      createdBy: actorId,
      locations: (dto.locations ?? []).map((l) => ({
        stateId: l.stateId ?? null,
        districtId: l.districtId ?? null,
        mandalId: l.mandalId ?? null,
        localityId: l.localityId ?? null,
        locationLabel: l.locationLabel,
      })),
    };
    return this.repository.create(input);
  }

  async update(
    articleId: string,
    impactId: string,
    dto: UpdateImpactDto,
    actorId: string,
    roles: string[],
  ): Promise<LocalImpact> {
    await this.assertCanEdit(articleId, actorId, roles);
    const existing = await this.repository.findRawById(impactId);
    if (!existing || existing.articleId !== articleId) {
      throw new NotFoundException(`Impact ${impactId} not found`);
    }
    this.validateContact(dto);

    const updated = await this.repository.update(impactId, {
      impactType: dto.impactType,
      status: dto.status,
      title: dto.title,
      whoIsAffected: dto.whoIsAffected,
      effectiveAt: dto.effectiveAt,
      deadlineAt: dto.deadlineAt,
      expiresAt: dto.expiresAt,
      officialUrl: dto.officialUrl,
      officialPhone: dto.officialPhone,
      officialContactName: dto.officialContactName,
      locations: dto.locations?.map((l) => ({
        stateId: l.stateId ?? null,
        districtId: l.districtId ?? null,
        mandalId: l.mandalId ?? null,
        localityId: l.localityId ?? null,
        locationLabel: l.locationLabel,
      })),
      updatedBy: actorId,
    });
    if (!updated) throw new NotFoundException(`Impact ${impactId} not found`);
    return updated;
  }

  async delete(
    articleId: string,
    impactId: string,
    actorId: string,
    roles: string[],
  ): Promise<void> {
    await this.assertCanEdit(articleId, actorId, roles);
    const existing = await this.repository.findRawById(impactId);
    if (!existing || existing.articleId !== articleId) {
      throw new NotFoundException(`Impact ${impactId} not found`);
    }
    await this.repository.delete(impactId);
  }
}
