import { BadRequestException, Inject, Injectable, NotFoundException, OnModuleInit } from '@nestjs/common';
import { UpdateUserPreferencesDto } from './dto/update-user-preferences.dto';
import { EVENT_PUBLISHER } from '../events/events.constants';
import { EventPublisher } from '../events/event-publisher.interface';
import { SUPPORTED_INTERESTS } from './personalization.constants';
import { UsersRepository } from './users.repository';
import { UserRecord } from './users.types';

@Injectable()
export class UsersService implements OnModuleInit {
  constructor(
    private readonly usersRepository: UsersRepository,
    @Inject(EVENT_PUBLISHER) private readonly eventPublisher: EventPublisher
  ) {}

  async onModuleInit(): Promise<void> {
    const autoMigrate = process.env.USER_SERVICE_AUTO_MIGRATE === 'true';
    if (autoMigrate) {
      await this.usersRepository.initSchema();
    }
  }

  async findById(id: string): Promise<UserRecord> {
    const user = await this.usersRepository.findById(id);
    if (!user) {
      throw new NotFoundException(`User ${id} not found`);
    }
    return user;
  }

  async findByEmail(email: string): Promise<UserRecord | null> {
    return this.usersRepository.findByEmail(email);
  }

  private static readonly MAX_SUPPRESSED = 20;

  async updatePreferences(id: string, payload: UpdateUserPreferencesDto): Promise<UserRecord> {
    const user = await this.usersRepository.findById(id);
    if (!user) {
      throw new NotFoundException(`User ${id} not found`);
    }

    // "Show fewer" is append-only: merge incoming slugs with the existing set,
    // de-duplicate, and cap at MAX_SUPPRESSED so the list cannot grow unbounded.
    let mergedSuppressed: string[] | undefined;
    if (payload.suppressedCategorySlugs !== undefined) {
      const existing = user.suppressedCategorySlugs ?? [];
      mergedSuppressed = Array.from(
        new Set([...existing, ...payload.suppressedCategorySlugs]),
      ).slice(0, UsersService.MAX_SUPPRESSED);
    }

    return this.usersRepository.updatePreferences(id, {
      interests: payload.interests,
      preferredLanguages: payload.preferredLanguages,
      district: payload.district,
      state: payload.state,
      mandalId: payload.mandalId,
      localityId: payload.localityId,
      suppressedCategorySlugs: mergedSuppressed,
    });
  }

  private assertKnownTopic(slug: string): void {
    if (!(SUPPORTED_INTERESTS as readonly string[]).includes(slug)) {
      throw new BadRequestException(`Unknown topic: ${slug}`);
    }
  }

  // Idempotent — following an already-followed topic just re-affirms it.
  async followTopic(userId: string, slug: string): Promise<UserRecord> {
    this.assertKnownTopic(slug);
    return this.usersRepository.followTopic(userId, slug);
  }

  async unfollowTopic(userId: string, slug: string): Promise<UserRecord> {
    this.assertKnownTopic(slug);
    return this.usersRepository.unfollowTopic(userId, slug);
  }

  async getReadHistory(userId: string, limit: number, offset: number) {
    return this.usersRepository.getReadHistory(userId, limit ?? 20, offset ?? 0);
  }

  async recordRead(userId: string, articleId: string, readDurationSeconds: number): Promise<void> {
    await this.usersRepository.recordRead(userId, articleId, readDurationSeconds);
    // This is the entry point the Flutter client actually calls
    // (`/users/me/history`) — publishing here, not just from feed-service's
    // parallel `/feed/read`, is what makes analytics-service's view-count
    // tracking (see its Kafka consumer) actually fire from real traffic.
    await this.eventPublisher.publish({
      name: 'user.read_article',
      payload: { userId, articleId, readDurationSeconds },
      occurredAt: new Date().toISOString()
    });
  }
}
