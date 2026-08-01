import { Reflector } from '@nestjs/core';
import { PollsController } from './polls.controller';
import { IS_PUBLIC_KEY, ROLES_KEY } from '../../common/auth/auth.constants';

/// These tests exercise the exact metadata JwtAuthGuard/RolesGuard read at
/// request time (see common/auth/*.guard.ts), i.e. they verify the
/// authorization wiring itself rather than re-testing the guards.
describe('PollsController authorization metadata', () => {
  const reflector = new Reflector();

  it('marks list() as public (guests can read poll results)', () => {
    const isPublic = reflector.get(IS_PUBLIC_KEY, PollsController.prototype.list);
    expect(isPublic).toBe(true);
  });

  it('marks getById() as public (guests can read poll results)', () => {
    const isPublic = reflector.get(IS_PUBLIC_KEY, PollsController.prototype.getById);
    expect(isPublic).toBe(true);
  });

  it('requires editor/admin roles to create a poll', () => {
    const roles = reflector.get(ROLES_KEY, PollsController.prototype.create);
    expect(roles).toEqual(['editor', 'admin']);
  });

  it('requires an authenticated user (or editor/admin) to cast a vote', () => {
    const roles = reflector.get(ROLES_KEY, PollsController.prototype.vote);
    expect(roles).toEqual(['user', 'editor', 'admin']);
  });

  it('does not mark create() or vote() as public', () => {
    expect(reflector.get(IS_PUBLIC_KEY, PollsController.prototype.create)).toBeUndefined();
    expect(reflector.get(IS_PUBLIC_KEY, PollsController.prototype.vote)).toBeUndefined();
  });
});
