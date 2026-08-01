import { Injectable, NotFoundException } from '@nestjs/common';
import { HiddenArticlesRepository } from './hidden-articles.repository';

@Injectable()
export class HiddenArticlesService {
  constructor(private readonly hiddenArticlesRepository: HiddenArticlesRepository) {}

  // Idempotent by design (ON CONFLICT ... DO UPDATE) — hiding an
  // already-hidden article is a no-op success, not a conflict.
  async hide(userId: string, articleId: string, reason?: string) {
    return this.hiddenArticlesRepository.hide(userId, articleId, reason);
  }

  async unhide(userId: string, articleId: string): Promise<boolean> {
    const removed = await this.hiddenArticlesRepository.unhide(userId, articleId);
    if (!removed) {
      throw new NotFoundException('Hidden article not found');
    }
    return true;
  }

  async list(userId: string, limit?: number, offset?: number) {
    return this.hiddenArticlesRepository.list(userId, limit ?? 50, offset ?? 0);
  }
}
