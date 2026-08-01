import 'reflect-metadata';
import { ValidationPipe } from '@nestjs/common';
import { NestFactory, Reflector } from '@nestjs/core';
import { Logger } from '@nestjs/common';
import helmet from 'helmet';
import { json, raw } from 'express';
import { AppModule } from './app.module';
import { JwtAuthGuard } from './common/auth/jwt-auth.guard';
import { RolesGuard } from './common/auth/roles.guard';
import { RateLimitGuard } from './common/guards/rate-limit.guard';
import { GlobalExceptionFilter } from './common/filters/http-exception.filter';
import { RequestIdInterceptor } from './common/interceptors/request-id.interceptor';
import { LoggingInterceptor } from './common/interceptors/logging.interceptor';
import { bootstrapSecrets } from './common/config/secrets-bootstrap';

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
  const logger = new Logger('Bootstrap');
  const startTime = Date.now();

  await bootstrapSecrets({
    serviceName: 'content-service',
    requiredSecrets: ['JWT_SECRET', 'POSTGRES_PASSWORD'],
    optionalSecrets: ['REDIS_PASSWORD', 'KAFKA_SASL_PASSWORD']
  });

  const app = await NestFactory.create(AppModule, { bodyParser: false });

  app.use('/v1/media/upload', raw({ type: '*/*', limit: '50mb' }));
  app.use(json({ limit: '2mb' }));

  app.enableShutdownHooks();

  app.use(helmet({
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
        frameAncestors: ["'none'"]
      }
    }
  }));

  const corsOrigins = getCorsOrigins();
  app.enableCors({
    origin: corsOrigins,
    credentials: true
  });

  app.setGlobalPrefix('v1');
  app.useGlobalPipes(
    new ValidationPipe({ whitelist: true, transform: true, forbidNonWhitelisted: true })
  );
  app.useGlobalFilters(new GlobalExceptionFilter());

  const reflector = app.get(Reflector);
  app.useGlobalGuards(
    new JwtAuthGuard(reflector),
    new RolesGuard(reflector),
    new RateLimitGuard(reflector)
  );
  app.useGlobalInterceptors(new RequestIdInterceptor(), new LoggingInterceptor());

  const port = Number(process.env.CONTENT_SERVICE_PORT ?? 3002);
  if (isNaN(port) || port <= 0) {
    throw new Error(`Invalid CONTENT_SERVICE_PORT: ${process.env.CONTENT_SERVICE_PORT}`);
  }

  await app.listen(port, '0.0.0.0');
  const duration = Date.now() - startTime;

  logger.log(JSON.stringify({
    event: 'server_startup',
    status: 'success',
    port,
    host: '0.0.0.0',
    nodeEnv: process.env.NODE_ENV ?? 'development',
    startupDurationMs: duration,
    timestamp: new Date().toISOString()
  }));
}

void bootstrap();
