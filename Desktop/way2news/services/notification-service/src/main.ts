import 'reflect-metadata';
import { ValidationPipe, Logger } from '@nestjs/common';
import { NestFactory, Reflector } from '@nestjs/core';
import helmet from 'helmet';
import { AppModule } from './app.module';
import { JwtAuthGuard } from './common/auth/jwt-auth.guard';
import { RolesGuard } from './common/auth/roles.guard';
import { RateLimitGuard } from './common/guards/rate-limit.guard';
import { GlobalExceptionFilter } from './common/filters/http-exception.filter';
import { RequestIdInterceptor } from './common/interceptors/request-id.interceptor';
import { LoggingInterceptor } from './common/interceptors/logging.interceptor';
import { bootstrapSecrets } from './common/config/secrets-bootstrap';

const logger = new Logger('Bootstrap');

function getCorsOrigins(): string[] {
  const envOrigins = process.env.CORS_ORIGIN;
  if (!envOrigins || envOrigins.trim() === '') {
    if (process.env.NODE_ENV === 'production') {
      throw new Error('CORS_ORIGIN must be set in production');
    }
    return ['http://localhost:3000', 'http://localhost:5173'];
  }
  return envOrigins.split(',').map((o) => o.trim());
}

async function bootstrap(): Promise<void> {
  await bootstrapSecrets({
    serviceName: 'notification-service',
    requiredSecrets: ['JWT_SECRET', 'POSTGRES_PASSWORD'],
    optionalSecrets: ['REDIS_PASSWORD', 'KAFKA_SASL_PASSWORD']
  });

  const app = await NestFactory.create(AppModule);

  app.enableShutdownHooks();

  app.use(
    helmet({
      contentSecurityPolicy: {
        directives: {
          defaultSrc: ["'self'"],
          scriptSrc: ["'self'"],
          styleSrc: ["'self'"],
          imgSrc: ["'self'"],
          connectSrc: ["'self'"],
          fontSrc: ["'self'"],
          objectSrc: ["'none'"],
          mediaSrc: ["'self'"],
          frameSrc: ["'none'"],
        },
      },
    }),
  );

  app.enableCors({
    origin: getCorsOrigins(),
    credentials: true,
  });

  app.setGlobalPrefix('v1');

  app.useGlobalPipes(
    new ValidationPipe({
      whitelist: true,
      transform: true,
      forbidNonWhitelisted: true,
    }),
  );

  app.useGlobalFilters(new GlobalExceptionFilter());

  const reflector = app.get(Reflector);
  app.useGlobalGuards(
    new JwtAuthGuard(reflector),
    new RolesGuard(reflector),
    new RateLimitGuard(reflector),
  );
  app.useGlobalInterceptors(new RequestIdInterceptor(), new LoggingInterceptor());

  const port = Number(process.env.NOTIFICATION_SERVICE_PORT ?? 3004);
  if (isNaN(port) || port <= 0) {
    throw new Error(`Invalid NOTIFICATION_SERVICE_PORT: ${process.env.NOTIFICATION_SERVICE_PORT}`);
  }

  // Graceful shutdown
  const signals: NodeJS.Signals[] = ['SIGTERM', 'SIGINT'];
  for (const signal of signals) {
    process.on(signal, async () => {
      logger.log(`Received ${signal}, starting graceful shutdown...`);
      await app.close();
      logger.log('notification-service shut down gracefully');
      process.exit(0);
    });
  }

  await app.listen(port, '0.0.0.0');

  const { attachWebSocketServer } = await import('./modules/realtime/attach-websocket.server');
  const { RealtimeService } = await import('./modules/realtime/realtime.service');
  const realtimeService = app.get(RealtimeService);
  attachWebSocketServer(app.getHttpServer(), realtimeService);

  const address = app.getHttpServer().address();
  const listenAddr = typeof address === 'object' ? address?.address ?? '0.0.0.0' : address;
  const listenPort = typeof address === 'object' ? address?.port ?? port : port;

  logger.log(
    JSON.stringify({
      event: 'server_started',
      service: 'notification-service',
      host: listenAddr,
      port: listenPort,
      env: process.env.NODE_ENV ?? 'development',
    }),
  );
}

void bootstrap();
