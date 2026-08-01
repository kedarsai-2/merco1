import {
  BadRequestException,
  ConflictException,
  Injectable,
  NotFoundException
} from '@nestjs/common';
import { PollsRepository } from './polls.repository';
import {
  CreatePollDto,
  CreatePollOptionDto
} from './dto/create-poll.dto';
import { ListPollsQueryDto } from './dto/list-polls-query.dto';
import { buildPollResults, isVotable, PollWithResults } from './poll.types';

const DEFAULT_LIST_LIMIT = 20;
const MAX_LIST_LIMIT = 50;

@Injectable()
export class PollsService {
  constructor(private readonly pollsRepository: PollsRepository) {}

  async create(dto: CreatePollDto, createdBy: string): Promise<PollWithResults> {
    const pollId = await this.pollsRepository.createPoll({
      question: dto.question,
      articleId: dto.articleId,
      category: dto.category,
      status: dto.status,
      opensAt: dto.opensAt,
      closesAt: dto.closesAt,
      options: dto.options.map((o: CreatePollOptionDto) => ({ text: o.text })),
      createdBy
    });
    return this.getById(pollId, createdBy);
  }

  async list(query: ListPollsQueryDto, userId?: string): Promise<PollWithResults[]> {
    const limit = Math.min(
      MAX_LIST_LIMIT,
      Math.max(1, parseInt(query.limit ?? '', 10) || DEFAULT_LIST_LIMIT)
    );
    const offset = Math.max(0, parseInt(query.offset ?? '', 10) || 0);

    const polls = await this.pollsRepository.list({
      articleId: query.articleId,
      category: query.category,
      status: query.status,
      limit,
      offset
    });

    return Promise.all(polls.map((poll) => this.hydrate(poll, userId)));
  }

  async getById(pollId: string, userId?: string): Promise<PollWithResults> {
    const poll = await this.pollsRepository.findById(pollId);
    if (!poll) {
      throw new NotFoundException(`Poll ${pollId} not found`);
    }
    return this.hydrate(poll, userId);
  }

  async castVote(pollId: string, optionId: string, userId: string): Promise<PollWithResults> {
    const poll = await this.pollsRepository.findById(pollId);
    if (!poll) {
      throw new NotFoundException(`Poll ${pollId} not found`);
    }

    if (!isVotable(poll)) {
      throw new ConflictException('This poll is not open for voting');
    }

    const optionValid = await this.pollsRepository.optionBelongsToPoll(pollId, optionId);
    if (!optionValid) {
      throw new BadRequestException('Selected option does not belong to this poll');
    }

    const outcome = await this.pollsRepository.vote(pollId, optionId, userId);
    if (!outcome.inserted && outcome.optionId !== optionId) {
      // Not a vote-change: the caller already voted for a *different*
      // option and this product does not support changing a vote.
      throw new ConflictException('You have already voted in this poll');
    }

    // Either newly inserted, or a safe idempotent replay of the same vote.
    return this.hydrate(poll, userId);
  }

  private async hydrate(poll: Parameters<typeof buildPollResults>[0], userId?: string) {
    const [options, tally, userVote] = await Promise.all([
      this.pollsRepository.findOptionsByPoll(poll.id),
      this.pollsRepository.getVoteTally(poll.id),
      userId ? this.pollsRepository.getUserVote(poll.id, userId) : Promise.resolve(null)
    ]);
    return buildPollResults(poll, options, tally, userVote);
  }
}
