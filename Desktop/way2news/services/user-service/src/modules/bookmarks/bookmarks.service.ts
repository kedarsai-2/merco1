import { ConflictException, Injectable, NotFoundException } from '@nestjs/common';
import { BookmarksRepository } from './bookmarks.repository';

@Injectable()
export class BookmarksService {
  constructor(private readonly bookmarksRepository: BookmarksRepository) {}

  async addBookmark(userId: string, articleId: string) {
    if (await this.bookmarksRepository.isBookmarked(userId, articleId)) {
      throw new ConflictException('Bookmark already exists');
    }
    return this.bookmarksRepository.addBookmark(userId, articleId);
  }

  async removeBookmark(userId: string, articleId: string): Promise<boolean> {
    const removed = await this.bookmarksRepository.removeBookmark(userId, articleId);
    if (!removed) {
      throw new NotFoundException('Bookmark not found');
    }
    return true;
  }

  async getBookmarks(userId: string, limit?: number, offset?: number) {
    return this.bookmarksRepository.getBookmarks(userId, limit ?? 50, offset ?? 0);
  }

  async isBookmarked(userId: string, articleId: string): Promise<boolean> {
    return this.bookmarksRepository.isBookmarked(userId, articleId);
  }

  async syncBookmarks(userId: string, articleIds: string[]) {
    return this.bookmarksRepository.syncBookmarks(userId, articleIds);
  }
}
