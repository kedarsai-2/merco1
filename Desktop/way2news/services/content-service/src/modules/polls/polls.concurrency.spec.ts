import { ConflictException } from '@nestjs/common';
import { PollsRepository } from './polls.repository';
import { PollsService } from './polls.service';
import { PollRecord } from './poll.types';

/// A minimal fake Postgres pool that faithfully reproduces the
/// ON CONFLICT (poll_id, user_id) DO NOTHING semantics the real
/// UNIQUE(poll_id, user_id) constraint on poll_votes provides — including
/// the race window between two concurrent "does a row exist" checks. This
/// is what proves duplicate votes are impossible under real concurrency,
/// not merely under sequential calls.
class FakeVotesPool {
  private votes: { pollId: string; optionId: string; userId: string }[] = [];

  async query(sql: string, values: unknown[] = []): Promise<{ rows: any[]; rowCount: number }> {
    if (sql.includes('INSERT INTO poll_votes')) {
      const [pollId, optionId, userId] = values as string[];
      // Force an async gap so two "concurrent" callers actually interleave
      // here, the same way two real DB connections racing an INSERT would.
      await new Promise((resolve) => setImmediate(resolve));
      const exists = this.votes.some((v) => v.pollId === pollId && v.userId === userId);
      if (exists) {
        return { rows: [], rowCount: 0 };
      }
      this.votes.push({ pollId, optionId, userId });
      return { rows: [{ optionId }], rowCount: 1 };
    }
    if (sql.includes('SELECT option_id AS "optionId" FROM poll_votes')) {
      const [pollId, userId] = values as string[];
      const vote = this.votes.find((v) => v.pollId === pollId && v.userId === userId);
      return { rows: vote ? [{ optionId: vote.optionId }] : [], rowCount: vote ? 1 : 0 };
    }
    throw new Error(`Unhandled query in FakeVotesPool: ${sql}`);
  }
}

describe('PollsRepository.vote — concurrency', () => {
  it('lets exactly one of two concurrent votes for the same option "win" the insert, and both agree on the outcome', async () => {
    const repository = new PollsRepository(new FakeVotesPool() as any);

    const [a, b] = await Promise.all([
      repository.vote('poll-1', 'opt-1', 'user-1'),
      repository.vote('poll-1', 'opt-1', 'user-1')
    ]);

    const inserted = [a, b].filter((r) => r.inserted);
    expect(inserted).toHaveLength(1);
    expect(a.optionId).toBe('opt-1');
    expect(b.optionId).toBe('opt-1');
  });

  it('resolves two concurrent votes for different options to a single winner — no double vote, no ambiguity', async () => {
    const repository = new PollsRepository(new FakeVotesPool() as any);

    const [a, b] = await Promise.all([
      repository.vote('poll-1', 'opt-1', 'user-1'),
      repository.vote('poll-1', 'opt-2', 'user-1')
    ]);

    const inserted = [a, b].filter((r) => r.inserted);
    expect(inserted).toHaveLength(1);
    // Whichever one lost the race reports the *winner's* option, not its
    // own requested option — that's what the service uses to detect the
    // "already voted for something else" conflict below.
    expect(a.optionId).toBe(b.optionId);
  });
});

describe('PollsService.castVote — concurrent duplicate submissions', () => {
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

  function makeService() {
    const votesRepository = new PollsRepository(new FakeVotesPool() as any);
    const repo = {
      findById: jest.fn().mockResolvedValue(activePoll),
      optionBelongsToPoll: jest.fn().mockResolvedValue(true),
      vote: votesRepository.vote.bind(votesRepository),
      findOptionsByPoll: jest.fn().mockResolvedValue([
        { id: 'opt-1', pollId: 'poll-1', text: 'India', sortOrder: 0 },
        { id: 'opt-2', pollId: 'poll-1', text: 'Australia', sortOrder: 1 }
      ]),
      getVoteTally: jest.fn().mockResolvedValue(new Map([['opt-1', 1]])),
      getUserVote: jest.fn().mockResolvedValue('opt-1')
    };
    return new PollsService(repo as any);
  }

  it('two identical concurrent votes for the same option both succeed (safe, idempotent)', async () => {
    const service = makeService();

    const results = await Promise.all([
      service.castVote('poll-1', 'opt-1', 'user-1'),
      service.castVote('poll-1', 'opt-1', 'user-1')
    ]);

    expect(results).toHaveLength(2);
    expect(results[0].userVote).toBe('opt-1');
    expect(results[1].userVote).toBe('opt-1');
  });

  it('two concurrent votes for different options: exactly one succeeds, the other is rejected as a conflict', async () => {
    const service = makeService();

    const outcomes = await Promise.allSettled([
      service.castVote('poll-1', 'opt-1', 'user-1'),
      service.castVote('poll-1', 'opt-2', 'user-1')
    ]);

    const fulfilled = outcomes.filter((o) => o.status === 'fulfilled');
    const rejected = outcomes.filter((o) => o.status === 'rejected');
    expect(fulfilled).toHaveLength(1);
    expect(rejected).toHaveLength(1);
    expect((rejected[0] as PromiseRejectedResult).reason).toBeInstanceOf(ConflictException);
  });
});
