import {
  CallHandler,
  ExecutionContext,
  Injectable,
  NestInterceptor
} from '@nestjs/common';
import { Logger } from '@nestjs/common';
import { Observable } from 'rxjs';
import { tap } from 'rxjs/operators';

@Injectable()
export class LoggingInterceptor implements NestInterceptor {
  private readonly logger = new Logger(LoggingInterceptor.name);

  intercept(context: ExecutionContext, next: CallHandler): Observable<unknown> {
    const request = context.switchToHttp().getRequest<{
      method: string;
      url: string;
      requestId?: string;
      user?: { sub: string };
    }>();
    const start = Date.now();

    return next.handle().pipe(
      tap(() => {
        const durationMs = Date.now() - start;
        const logLine = JSON.stringify({
          method: request.method,
          path: request.url,
          statusCode: 200,
          durationMs,
          requestId: request.requestId,
          userId: request.user?.sub
        });
        this.logger.log(logLine);
      })
    );
  }
}
