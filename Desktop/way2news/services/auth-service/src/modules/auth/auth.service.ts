import { Injectable, UnauthorizedException } from '@nestjs/common';
import { createHash, randomUUID } from 'crypto';
import { JwtPayload, sign, verify } from 'jsonwebtoken';
import { IntrospectRequestDto } from './dto/introspect-request.dto';
import { TokenRequestDto } from './dto/token-request.dto';
import { AccessClaims, TokenPair } from './auth.types';

type RefreshRecord = {
  subject: string;
  roles: string[];
  scope: string;
  expiresAt: number;
};

@Injectable()
export class AuthService {
  private readonly refreshStore = new Map<string, RefreshRecord>();

  issueToken(payload: TokenRequestDto): TokenPair {
    switch (payload.grant_type) {
      case 'password':
        return this.issuePasswordGrant(payload);
      case 'refresh_token':
        return this.issueRefreshGrant(payload);
      case 'client_credentials':
        return this.issueClientCredentialsGrant(payload);
      default:
        throw new UnauthorizedException('Unsupported grant_type');
    }
  }

  introspect(payload: IntrospectRequestDto): Record<string, unknown> {
    const secret = this.getSecret();
    try {
      const decoded = verify(payload.token, secret, {
        algorithms: [this.getAlgorithm()],
        issuer: this.getIssuer(),
        audience: this.getAudience()
      }) as JwtPayload & { roles?: string[]; scope?: string };

      return {
        active: true,
        sub: decoded.sub,
        roles: decoded.roles ?? [],
        scope: decoded.scope ?? '',
        exp: decoded.exp
      };
    } catch {
      return { active: false };
    }
  }

  getJwks(): Record<string, unknown> {
    return {
      keys: [
        {
          kty: 'oct',
          alg: this.getAlgorithm(),
          kid: 'nexvaani-hs256'
        }
      ]
    };
  }

  private issuePasswordGrant(payload: TokenRequestDto): TokenPair {
    if (!payload.username || !payload.password) {
      throw new UnauthorizedException('username and password are required');
    }

    const adminEmail = this.requireEnv('AUTH_ADMIN_EMAIL');
    const adminPassword = this.requireEnv('AUTH_ADMIN_PASSWORD');
    if (payload.username !== adminEmail || payload.password !== adminPassword) {
      throw new UnauthorizedException('Invalid credentials');
    }

    return this.buildTokenPair({
      sub: payload.username,
      roles: ['admin'],
      scope: payload.scope ?? 'openid profile email'
    });
  }

  private issueClientCredentialsGrant(payload: TokenRequestDto): TokenPair {
    const expectedClientId = this.requireEnv('AUTH_SERVICE_CLIENT_ID');
    const expectedClientSecret = this.requireEnv('AUTH_SERVICE_CLIENT_SECRET');

    if (payload.client_id !== expectedClientId || payload.client_secret !== expectedClientSecret) {
      throw new UnauthorizedException('Invalid client credentials');
    }

    return this.buildTokenPair({
      sub: `service:${payload.client_id}`,
      roles: ['service'],
      scope: payload.scope ?? 'service:internal'
    }, false);
  }

  private requireEnv(name: string): string {
    const value = process.env[name];
    if (!value || value === '' || value === 'change-me' || value === 'replace-me' || value === 'replace-with') {
      throw new UnauthorizedException(`Service misconfiguration: ${name} is not set`);
    }
    return value;
  }

  private issueRefreshGrant(payload: TokenRequestDto): TokenPair {
    if (!payload.refresh_token) {
      throw new UnauthorizedException('refresh_token is required');
    }

    const key = this.hash(payload.refresh_token);
    const record = this.refreshStore.get(key);
    if (!record || record.expiresAt < Date.now()) {
      this.refreshStore.delete(key);
      throw new UnauthorizedException('Invalid refresh token');
    }

    this.refreshStore.delete(key);
    return this.buildTokenPair({
      sub: record.subject,
      roles: record.roles,
      scope: record.scope
    });
  }

  private buildTokenPair(claims: {
    sub: string;
    roles: string[];
    scope: string;
  }, withRefresh = true): TokenPair {
    const accessTtl = Number(process.env.AUTH_ACCESS_TOKEN_TTL ?? '900');
    const refreshTtl = Number(process.env.AUTH_REFRESH_TOKEN_TTL ?? '1209600');
    const now = Math.floor(Date.now() / 1000);

    const accessPayload: AccessClaims = {
      sub: claims.sub,
      roles: claims.roles,
      scope: claims.scope,
    };

    const access_token = sign(accessPayload, this.getSecret(), {
      algorithm: this.getAlgorithm(),
      expiresIn: accessTtl,
      keyid: 'nexvaani-hs256',
      issuer: this.getIssuer(),
      audience: this.getAudience()
    });

    if (!withRefresh) {
      return {
        access_token,
        token_type: 'Bearer',
        expires_in: accessTtl
      };
    }

    const refreshToken = randomUUID();
    this.refreshStore.set(this.hash(refreshToken), {
      subject: claims.sub,
      roles: claims.roles,
      scope: claims.scope,
      expiresAt: (now + refreshTtl) * 1000
    });

    return {
      access_token,
      refresh_token: refreshToken,
      token_type: 'Bearer',
      expires_in: accessTtl
    };
  }

  private getSecret(): string {
    const secret = process.env.JWT_SECRET;
    if (!secret) {
      throw new UnauthorizedException('JWT secret not configured');
    }
    return secret;
  }

  private getAlgorithm(): 'HS256' {
    return 'HS256';
  }

  private getIssuer(): string {
    return process.env.AUTH_ISSUER ?? 'nexvaani-auth';
  }

  private getAudience(): string {
    return process.env.AUTH_AUDIENCE ?? 'nexvaani-api';
  }

  private hash(value: string): string {
    return createHash('sha256').update(value).digest('hex');
  }
}
