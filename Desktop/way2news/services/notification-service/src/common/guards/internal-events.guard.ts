import {
  CanActivate,
  ExecutionContext,
  ForbiddenException,
  Injectable,
} from '@nestjs/common';

@Injectable()
export class InternalEventsGuard implements CanActivate {
  canActivate(context: ExecutionContext): boolean {
    const expected = process.env.INTERNAL_EVENTS_SECRET?.trim();
    if (!expected) {
      return true;
    }

    const request = context.switchToHttp().getRequest<{
      headers: { 'x-internal-events-secret'?: string };
    }>();
    const provided = request.headers['x-internal-events-secret'];

    if (provided !== expected) {
      throw new ForbiddenException('Invalid internal events secret');
    }

    return true;
  }
}
