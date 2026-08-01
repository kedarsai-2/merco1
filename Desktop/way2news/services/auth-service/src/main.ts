import 'reflect-metadata';
import { ValidationPipe } from '@nestjs/common';
import { NestFactory } from '@nestjs/core';
import helmet from 'helmet';
import { AppModule } from './app.module';
import { bootstrapSecrets } from './common/config/secrets-bootstrap';

async function bootstrap(): Promise<void> {
  await bootstrapSecrets({
    serviceName: 'auth-service',
    requiredSecrets: ['JWT_SECRET', 'AUTH_ADMIN_PASSWORD', 'AUTH_SERVICE_CLIENT_SECRET'],
    optionalSecrets: []
  });

  const app = await NestFactory.create(AppModule);

  app.enableShutdownHooks();
  app.use(helmet());
  app.enableCors({
    origin: getCorsOrigins(),
    credentials: true
  });
  app.setGlobalPrefix('v1');
  app.useGlobalPipes(
    new ValidationPipe({
      whitelist: true,
      transform: true,
      forbidNonWhitelisted: true
    })
  );

  await app.listen(process.env.AUTH_SERVICE_PORT ? Number(process.env.AUTH_SERVICE_PORT) : 3000);
}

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

void bootstrap();
