import { Injectable, NestMiddleware } from '@nestjs/common';
import { Request, Response, NextFunction } from 'express';
import { trace, context, SpanStatusCode } from '@opentelemetry/api';

@Injectable()
export class TracingMiddleware implements NestMiddleware {
  use(request: Request, response: Response, next: NextFunction) {
    const spanName = `${request.method} ${this.normalizePath(request.route?.path ?? request.url)}`;
    const tracer = trace.getTracer('nexvaani-server');

    const span = tracer.startSpan(spanName, {
      attributes: {
        'http.method': request.method,
        'http.target': request.url,
        'http.route': request.route?.path ?? request.url,
        'user.agent': request.headers['user-agent'],
      },
    });

    return context.with(trace.setSpan(context.active(), span), () => {
      next();
      span.setStatus({
        code: response.statusCode >= 400 ? SpanStatusCode.ERROR : SpanStatusCode.OK,
      });
      span.setAttribute('http.status_code', response.statusCode);
      span.end();
    });
  }

  private normalizePath(path: string): string {
    if (!path || path === '/') return '/';
    return path.replace(/\/\d+/g, '/:id').replace(/\/[a-f0-9-]{36}/gi, '/:uuid');
  }
}
