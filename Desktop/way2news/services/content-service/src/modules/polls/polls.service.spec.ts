import { BadRequestException, ConflictException, NotFoundException } from '@nestjs/common';
import { PollsService } from './polls.service';
import { PollRecord } from './poll.types';

const createMockRepository = (overrides: Record<string, jest.Mock> = {}) => ({
  findById: jest.fn(),
  list: jest.fn(),
  findOptionsByPoll: jest.fn(),
  optionBelongsToPoll: jest.fn(),
  getVoteTally: jest.fn(),
  getUserVote: jest.fn(),
  vote: jest.fn(),
  createPoll: jest.fn(),
  ...overrides
});

const activePoll: PollRecord = {
  id: 'poll-1',
  articleId: null,
  category: 'Sports',
  question: 'Who wins?',
  status: 'active',
  opensAt: null,
  closesAt: null,
  createdBy: 'editor-1',
  createdAt: '2026-01-01T00:00:00.000Z',
  updatedAt: '2026-01-01T00:00:00.000Z'
};

const options = [
  { id: 'opt-1', pollId: 'poll-1', text: 'India', sortOrder: 0 },
  { id: 'opt-2', pollId: 'poll-1', text: 'Australia', sortOrder: 1 },
  { id: 'opt-3', pollId: 'poll-1', text: 'England', sortOrder: 2 }
];

describe('PollsService', () => {
  let repo: ReturnType<typeof createMockRepository>;
  let service: PollsService;

  beforeEach(() => {
    jest.clearAllMocks();
    repo = createMockRepository();
    service = new PollsService(repo as any);
  });

  describe('getById', () => {
    it('throws NotFoundException for a missing poll', async () => {
      repo.findById.mockResolvedValue(null);

      await expect(service.getById('missing')).rejects.toThrow(NotFoundException);
    });

    it('computes vote totals and percentages without exposing voter identities', async () => {
      repo.findById.mockResolvedValue(activePoll);
      repo.findOptionsByPoll.mockResolvedValue(options);
      repo.getVoteTally.mockResolvedValue(
        new Map([
          ['opt-1', 3],
          ['opt-2', 1]
        ])
      );
      repo.getUserVote.mockResolvedValue('opt-1');

      const result = await service.getById('poll-1', 'user-1');

      expect(result.totalVotes).toBe(4);
      expect(result.options).toEqual([
        { id: 'opt-1', text: 'India', sortOrder: 0, votes: 3, percentage: 75 },
        { id: 'opt-2', text: 'Australia', sortOrder: 1, votes: 1, percentage: 25 },
        { id: 'opt-3', text: 'England', sortOrder: 2, votes: 0, percentage: 0 }
      ]);
      expect(result.userVote).toBe('opt-1');
      // Only the caller's own vote is surfaced — no list of voters, no
      // other users' identities anywhere in the payload.
      expect(JSON.stringify(result)).not.toMatch(/voterId|voters|userId/i);
    });

    it('omits userVote when no user is authenticated', async () => {
      repo.findById.mockResolvedValue(activePoll);
      repo.findOptionsByPoll.mockResolvedValue(options);
      repo.getVoteTally.mockResolvedValue(new Map());

      const result = await service.getById('poll-1');

      expect(result.userVote).toBeNull();
      expect(repo.getUserVote).not.toHaveBeenCalled();
    });

    it('reports isVotable=false for a draft poll', async () => {
      repo.findById.mockResolvedValue({ ...activePoll, status: 'draft' });
      repo.findOptionsByPoll.mockResolvedValue(options);
      repo.getVoteTally.mockResolvedValue(new Map());

      const result = await service.getById('poll-1');

      expect(result.isVotable).toBe(false);
    });

    it('reports isVotable=false once closesAt has passed even if status is still active', async () => {
      repo.findById.mockResolvedValue({
        ...activePoll,
        closesAt: '2020-01-01T00:00:00.000Z'
      });
      repo.findOptionsByPoll.mockResolvedValue(options);
      repo.getVoteTally.mockResolvedValue(new Map());

      const result = await service.getById('poll-1');

      expect(result.isVotable).toBe(false);
    });
  });

  describe('castVote', () => {
    it('throws NotFoundException for a missing poll', async () => {
      repo.findById.mockResolvedValue(null);

      await expect(service.castVote('missing', 'opt-1', 'user-1')).rejects.toThrow(
        NotFoundException
      );
      expect(repo.vote).not.toHaveBeenCalled();
    });

    it('throws ConflictException when the poll is a draft (not yet open)', async () => {
      repo.findById.mockResolvedValue({ ...activePoll, status: 'draft' });

      await expect(service.castVote('poll-1', 'opt-1', 'user-1')).rejects.toThrow(
        ConflictException
      );
      expect(repo.vote).not.toHaveBeenCalled();
    });

    it('throws ConflictException when the poll is closed', async () => {
      repo.findById.mockResolvedValue({ ...activePoll, status: 'closed' });

      await expect(service.castVote('poll-1', 'opt-1', 'user-1')).rejects.toThrow(
        ConflictException
      );
      expect(repo.vote).not.toHaveBeenCalled();
    });

    it('throws ConflictException when voting before opensAt', async () => {
      const future = new Date(Date.now() + 60_000).toISOString();
      repo.findById.mockResolvedValue({ ...activePoll, opensAt: future });

      await expect(service.castVote('poll-1', 'opt-1', 'user-1')).rejects.toThrow(
        ConflictException
      );
    });

    it('throws ConflictException when voting after closesAt', async () => {
      const past = new Date(Date.now() - 60_000).toISOString();
      repo.findById.mockResolvedValue({ ...activePoll, closesAt: past });

      await expect(service.castVote('poll-1', 'opt-1', 'user-1')).rejects.toThrow(
        ConflictException
      );
    });

    it('throws BadRequestException when the option does not belong to the poll', async () => {
      repo.findById.mockResolvedValue(activePoll);
      repo.optionBelongsToPoll.mockResolvedValue(false);

      await expect(service.castVote('poll-1', 'opt-from-other-poll', 'user-1')).rejects.toThrow(
        BadRequestException
      );
      expect(repo.vote).not.toHaveBeenCalled();
    });

    it('records a fresh vote and returns updated results', async () => {
      repo.findById.mockResolvedValue(activePoll);
      repo.optionBelongsToPoll.mockResolvedValue(true);
      repo.vote.mockResolvedValue({ inserted: true, optionId: 'opt-1' });
      repo.findOptionsByPoll.mockResolvedValue(options);
      repo.getVoteTally.mockResolvedValue(new Map([['opt-1', 1]]));
      repo.getUserVote.mockResolvedValue('opt-1');

      const result = await service.castVote('poll-1', 'opt-1', 'user-1');

      expect(repo.vote).toHaveBeenCalledWith('poll-1', 'opt-1', 'user-1');
      expect(result.userVote).toBe('opt-1');
      expect(result.totalVotes).toBe(1);
    });

    it('is idempotent: resubmitting the same option after already voting succeeds without error', async () => {
      repo.findById.mockResolvedValue(activePoll);
      repo.optionBelongsToPoll.mockResolvedValue(true);
      repo.vote.mockResolvedValue({ inserted: false, optionId: 'opt-1' });
      repo.findOptionsByPoll.mockResolvedValue(options);
      repo.getVoteTally.mockResolvedValue(new Map([['opt-1', 1]]));
      repo.getUserVote.mockResolvedValue('opt-1');

      const result = await service.castVote('poll-1', 'opt-1', 'user-1');

      expect(result.userVote).toBe('opt-1');
    });

    it('rejects changing to a different option once already voted (no vote-changing support)', async () => {
      repo.findById.mockResolvedValue(activePoll);
      repo.optionBelongsToPoll.mockResolvedValue(true);
      repo.vote.mockResolvedValue({ inserted: false, optionId: 'opt-1' });

      await expect(service.castVote('poll-1', 'opt-2', 'user-1')).rejects.toThrow(
        ConflictException
      );
    });
  });

  describe('create', () => {
    it('passes the authenticated creator through to the repository', async () => {
      repo.createPoll.mockResolvedValue('poll-1');
      repo.findById.mockResolvedValue(activePoll);
      repo.findOptionsByPoll.mockResolvedValue(options);
      repo.getVoteTally.mockResolvedValue(new Map());
      repo.getUserVote.mockResolvedValue(null);

      await service.create(
        {
          question: 'Who wins?',
          options: [{ text: 'India' }, { text: 'Australia' }]
        } as any,
        'editor-1'
      );

      expect(repo.createPoll).toHaveBeenCalledWith(
        expect.objectContaining({ createdBy: 'editor-1' })
      );
    });
  });
});
