import {
  Injectable,
  NestInterceptor,
  ExecutionContext,
  CallHandler,
} from '@nestjs/common';
import { Observable } from 'rxjs';
import { tap } from 'rxjs/operators';
import { randomUUID } from 'crypto';
import { Request, Response } from 'express';

@Injectable()
export class RequestIdInterceptor implements NestInterceptor {
  intercept(context: ExecutionContext, next: CallHandler): Observable<unknown> {
    const request = context.switchToHttp().getRequest<Request>();
    const response = context.switchToHttp().getResponse<Response>();

    const requestId = request.headers['x-request-id'] as string;
    const finalRequestId = requestId ?? randomUUID();

    request.headers['x-request-id'] = finalRequestId;
    response.setHeader('X-Request-ID', finalRequestId);

    return next.handle().pipe(
      tap(() => {
        response.setHeader('X-Request-ID', finalRequestId);
      }),
    );
  }
}
