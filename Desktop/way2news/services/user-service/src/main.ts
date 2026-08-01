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
import { validateProductionConfig } from './common/config/production-config';

async function bootstrap(): Promise<void> {
  const logger = new Logger('Bootstrap');
  validateProductionConfig();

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

  await bootstrapSecrets({
    serviceName: 'user-service',
    requiredSecrets: ['JWT_SECRET', 'POSTGRES_PASSWORD'],
    optionalSecrets: ['REDIS_PASSWORD', 'KAFKA_SASL_PASSWORD']
  });

  const app = await NestFactory.create(AppModule);

  app.enableShutdownHooks();

  app.use(helmet({
    contentSecurityPolicy: {
      directives: {
        defaultSrc: ["'self'"],
        scriptSrc: ["'self'"],
        styleSrc: ["'self'"],
        imgSrc: ["'self'", 'data:', 'https:'],
        connectSrc: ["'self'"],
        fontSrc: ["'self'"],
        objectSrc: ["'none'"],
        mediaSrc: ["'self'"],
        frameSrc: ["'none'"],
      },
    },
    hsts: {
      maxAge: 31536000,
      includeSubDomains: true,
      preload: true,
    },
    noSniff: true,
    xssFilter: true,
    ieNoOpen: true,
    hidePoweredBy: true,
  }));

  app.enableCors({
    origin: getCorsOrigins(),
    credentials: true,
    methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'],
    allowedHeaders: ['Content-Type', 'Authorization', 'X-Request-ID', 'X-Idempotency-Key'],
    exposedHeaders: ['X-Request-ID', 'X-RateLimit-Limit', 'X-RateLimit-Remaining', 'X-RateLimit-Reset'],
    maxAge: 86400,
  });

  app.setGlobalPrefix('v1', {
    exclude: ['health', 'metrics'],
  });

  app.useGlobalPipes(
    new ValidationPipe({
      whitelist: true,
      transform: true,
      forbidNonWhitelisted: true,
      transformOptions: { enableImplicitConversion: true },
    }),
  );

  app.useGlobalFilters(new GlobalExceptionFilter());

  const reflector = app.get(Reflector);
  app.useGlobalGuards(
    new JwtAuthGuard(reflector),
    new RolesGuard(reflector),
    new RateLimitGuard(reflector),
  );
  app.useGlobalInterceptors(
    new RequestIdInterceptor(),
    new LoggingInterceptor(),
  );

  const port = Number(process.env.USER_SERVICE_PORT ?? 3001);
  if (isNaN(port) || port <= 0) {
    logger.error(`Invalid USER_SERVICE_PORT: ${process.env.USER_SERVICE_PORT}`);
    process.exit(1);
  }

  await app.listen(port, '0.0.0.0');

  logger.log(
    JSON.stringify({
      event: 'server_started',
      service: 'user-service',
      port,
      nodeEnv: process.env.NODE_ENV,
      version: process.env.SERVICE_VERSION ?? 'unknown',
    }),
  );

  process.on('SIGTERM', async () => {
    logger.log('SIGTERM received, initiating graceful shutdown');
    await app.close();
    process.exit(0);
  });

  process.on('SIGINT', async () => {
    logger.log('SIGINT received, initiating graceful shutdown');
    await app.close();
    process.exit(0);
  });
}

void bootstrap().catch((error) => {
  console.error('Failed to start application:', error);
  process.exit(1);
});
