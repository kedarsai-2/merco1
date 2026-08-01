import { Injectable, OnModuleInit, NestInterceptor, ExecutionContext, CallHandler, Module } from '@nestjs/common';
import { Observable } from 'rxjs';
import { tap } from 'rxjs/operators';
import { Registry, Histogram, Counter, Gauge, collectDefaultMetrics } from 'prom-client';
import { Request, Response } from 'express';

export const register = new Registry();

export const httpRequestDuration = new Histogram({
  name: 'http_request_duration_ms',
  help: 'Duration of HTTP requests in milliseconds',
  labelNames: ['method', 'path', 'status', 'service'],
  buckets: [5, 10, 25, 50, 100, 250, 500, 1000, 2500, 5000],
  registers: [register],
});

export const httpRequestTotal = new Counter({
  name: 'http_requests_total',
  help: 'Total number of HTTP requests',
  labelNames: ['method', 'path', 'status', 'service'],
  registers: [register],
});

export const httpRequestErrors = new Counter({
  name: 'http_errors_total',
  help: 'Total number of HTTP errors',
  labelNames: ['method', 'path', 'status', 'service'],
  registers: [register],
});

export const dbPoolConnections = new Gauge({
  name: 'db_pool_connections',
  help: 'Number of active database connections',
  labelNames: ['service', 'state'],
  registers: [register],
});

export const kafkaMessagesPublished = new Counter({
  name: 'kafka_messages_published_total',
  help: 'Total Kafka messages published',
  labelNames: ['service', 'topic', 'event'],
  registers: [register],
});

export const kafkaMessagesConsumed = new Counter({
  name: 'kafka_messages_consumed_total',
  help: 'Total Kafka messages consumed',
  labelNames: ['service', 'topic', 'event'],
  registers: [register],
});

@Injectable()
export class MetricsService implements OnModuleInit {
  onModuleInit() {
    collectDefaultMetrics({
      register,
      labels: { service: process.env.SERVICE_NAME ?? 'unknown' },
    });
  }

  recordRequest(
    method: string,
    path: string,
    status: number,
    durationMs: number,
    service?: string,
  ) {
    const svc = service ?? process.env.SERVICE_NAME ?? 'unknown';
    const p = this.normalizePath(path);
    httpRequestDuration.labels(method, p, String(status), svc).observe(durationMs);
    httpRequestTotal.labels(method, p, String(status), svc).inc();
    if (status >= 400) {
      httpRequestErrors.labels(method, p, String(status), svc).inc();
    }
  }

  recordPublished(topic: string, event: string, service?: string) {
    kafkaMessagesPublished
      .labels(service ?? process.env.SERVICE_NAME ?? 'unknown', topic, event)
      .inc();
  }

  recordConsumed(topic: string, event: string, service?: string) {
    kafkaMessagesConsumed
      .labels(service ?? process.env.SERVICE_NAME ?? 'unknown', topic, event)
      .inc();
  }

  getMetrics(): Promise<string> {
    return register.metrics();
  }

  private normalizePath(path: string): string {
    if (!path || path === '/') return '/';
    return path
      .replace(/\/\d+/g, '/:id')
      .replace(/\/[a-f0-9-]{36}/gi, '/:uuid');
  }
}

@Injectable()
export class MetricsInterceptor implements NestInterceptor {
  constructor(private readonly metrics: MetricsService) {}

  intercept(context: ExecutionContext, next: CallHandler): Observable<unknown> {
    const req = context.switchToHttp().getRequest<Request>();
    const start = Date.now();
    const method = req.method;
    const path = (req.route as { path?: string })?.path ?? req.url;

    return next.handle().pipe(
      tap({
        next: () => {
          const res = context.switchToHttp().getResponse<Response>();
          this.metrics.recordRequest(method, path, res.statusCode, Date.now() - start);
        },
        error: () => {
          this.metrics.recordRequest(method, path, 500, Date.now() - start);
        },
      }),
    );
  }
}

@Module({
  providers: [MetricsService, MetricsInterceptor],
  exports: [MetricsService],
})
export class ObservabilityModule {}
