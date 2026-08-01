export type PollStatus = 'draft' | 'active' | 'closed';

export type PollRecord = {
  id: string;
  articleId: string | null;
  category: string | null;
  question: string;
  status: PollStatus;
  opensAt: string | null;
  closesAt: string | null;
  createdBy: string | null;
  createdAt: string;
  updatedAt: string;
};

export type PollOptionRecord = {
  id: string;
  pollId: string;
  text: string;
  sortOrder: number;
};

export type CreatePollOptionInput = {
  text: string;
};

export type CreatePollInput = {
  question: string;
  articleId?: string;
  category?: string;
  status?: 'draft' | 'active';
  opensAt?: string;
  closesAt?: string;
  options: CreatePollOptionInput[];
  createdBy: string;
};

export type ListPollsFilter = {
  articleId?: string;
  category?: string;
  status?: PollStatus;
  limit: number;
  offset: number;
};

/// Outcome of an INSERT ... ON CONFLICT DO NOTHING vote attempt: `inserted`
/// tells the caller whether *this* request created the vote row, or whether
/// a prior request (possibly a concurrent one) already had — in which case
/// `optionId` reports whichever option that existing vote actually recorded.
export type VoteAttemptResult = {
  inserted: boolean;
  optionId: string;
};

/// A single option's tallied result — vote counts are always derived from
/// `poll_votes` server-side, never accepted from the client.
export type PollOptionResult = {
  id: string;
  text: string;
  sortOrder: number;
  votes: number;
  percentage: number;
};

/// Public-facing poll representation. Deliberately carries no voter
/// identity or per-user data beyond `userVote` for the caller's own vote.
export type PollWithResults = {
  id: string;
  articleId: string | null;
  category: string | null;
  question: string;
  status: PollStatus;
  opensAt: string | null;
  closesAt: string | null;
  createdAt: string;
  updatedAt: string;
  options: PollOptionResult[];
  totalVotes: number;
  userVote: string | null;
  isVotable: boolean;
};

export function isVotable(poll: PollRecord, now: Date = new Date()): boolean {
  if (poll.status !== 'active') return false;
  if (poll.opensAt && now < new Date(poll.opensAt)) return false;
  if (poll.closesAt && now > new Date(poll.closesAt)) return false;
  return true;
}

export function buildPollResults(
  poll: PollRecord,
  options: PollOptionRecord[],
  tally: Map<string, number>,
  userVote: string | null
): PollWithResults {
  const totalVotes = options.reduce((sum, o) => sum + (tally.get(o.id) ?? 0), 0);
  const results: PollOptionResult[] = options
    .slice()
    .sort((a, b) => a.sortOrder - b.sortOrder)
    .map((option) => {
      const votes = tally.get(option.id) ?? 0;
      const percentage = totalVotes > 0 ? Math.round((votes / totalVotes) * 1000) / 10 : 0;
      return {
        id: option.id,
        text: option.text,
        sortOrder: option.sortOrder,
        votes,
        percentage
      };
    });

  return {
    id: poll.id,
    articleId: poll.articleId,
    category: poll.category,
    question: poll.question,
    status: poll.status,
    opensAt: poll.opensAt,
    closesAt: poll.closesAt,
    createdAt: poll.createdAt,
    updatedAt: poll.updatedAt,
    options: results,
    totalVotes,
    userVote,
    isVotable: isVotable(poll)
  };
}
