import {
  HttpException,
  HttpStatus,
  Injectable,
  Logger,
  NotFoundException,
  UnauthorizedException,
} from '@nestjs/common';
import { createHash, randomBytes, randomInt } from 'crypto';
import { hash, compare } from 'bcryptjs';
import { sign, type SignOptions } from 'jsonwebtoken';
import { UsersRepository } from '../users/users.repository';
import { OtpRepository } from './otp.repository';
import { AuthTokens } from './otp.types';
import { EmailService } from '../email/email.service';
import { OtpRateLimiterService } from './otp-rate-limiter.service';

const OTP_TTL_SECONDS = 600;
const REFRESH_TOKEN_TTL_SECONDS = 7 * 24 * 60 * 60;
const ACCESS_TOKEN_TTL = '15m';
const BCRYPT_ROUNDS = 12;

function determineRoles(email: string): string[] {
  const editorAllowlist = (process.env.EDITOR_EMAIL_ALLOWLIST ?? '')
    .split(',')
    .map(e => e.trim().toLowerCase())
    .filter(Boolean);
  const reporterSuffixes = (process.env.REPORTER_EMAIL_SUFFIX ?? '@reporter.nexvaani')
    .split(',')
    .map(s => s.trim().toLowerCase())
    .filter(Boolean);

  const normalizedEmail = email.toLowerCase();

  // Editor allowlist check
  if (editorAllowlist.includes(normalizedEmail)) {
    return ['user', 'editor'];
  }

  // Reporter domain/suffix check
  for (const suffix of reporterSuffixes) {
    if (normalizedEmail.endsWith(suffix)) {
      return ['user', 'reporter'];
    }
  }

  return ['user'];
}

function hashRefreshToken(raw: string): string {
  // Refresh tokens are high-entropy; SHA-256 enables equality lookup (bcrypt cannot).
  return createHash('sha256').update(raw).digest('hex');
}

@Injectable()
export class OtpService {
  private readonly logger = new Logger(OtpService.name);

  constructor(
    private readonly otpRepository: OtpRepository,
    private readonly usersRepository: UsersRepository,
    private readonly emailService: EmailService,
    private readonly otpRateLimiter: OtpRateLimiterService,
  ) {}

  generateOtpCode(): string {
    return String(randomInt(100000, 999999));
  }

  async sendOtp(email: string): Promise<{ maskedEmail: string }> {
    const normalizedEmail = email.toLowerCase().trim();
    const testMode = process.env.OTP_TEST_MODE === 'true';
    const testSuffix = process.env.OTP_TEST_EMAIL_SUFFIX ?? '@integration.nexvaani.test';

    // Per-recipient rate limiting: resend cooldown + max sends per window.
    // Skip rate limiting only for known test addresses in test mode.
    if (!testMode || !normalizedEmail.endsWith(testSuffix)) {
      await this.otpRateLimiter.checkSendAllowed(normalizedEmail);
    }

    const code =
      testMode && normalizedEmail.endsWith(testSuffix)
        ? (process.env.OTP_TEST_CODE ?? '123456')
        : this.generateOtpCode();
    const hashedOtp = await hash(code, BCRYPT_ROUNDS);

    await this.otpRepository.create(normalizedEmail, hashedOtp, OTP_TTL_SECONDS);

    // Send real email in production (when not in test mode)
    if (!testMode || !normalizedEmail.endsWith(testSuffix)) {
      await this.emailService.sendOtpEmail(normalizedEmail, code);
    }

    const masked = normalizedEmail.slice(0, 2) + '***' + normalizedEmail.slice(normalizedEmail.lastIndexOf('@'));
    this.logger.log(`OTP sent to ${masked}`);

    return { maskedEmail: masked };
  }

  async verifyOtp(email: string, plainOtp: string, deviceName: string | undefined): Promise<AuthTokens> {
    const normalizedEmail = email.toLowerCase().trim();
    const existing = await this.otpRepository.findLatestByEmail(normalizedEmail);

    if (!existing) {
      throw new NotFoundException('OTP not found. Request a new code.');
    }

    if (existing.attempts >= existing.maxAttempts) {
      throw new HttpException(
        'OTP attempts exhausted. Request a new code.',
        HttpStatus.TOO_MANY_REQUESTS,
      );
    }

    const isValid = await compare(plainOtp, existing.hashedOtp);

    await this.otpRepository.incrementAttempts(existing.id);

    if (!isValid) {
      const remaining = existing.maxAttempts - existing.attempts - 1;
      if (remaining <= 0) {
        throw new HttpException(
          'OTP attempts exhausted. Request a new code.',
          HttpStatus.TOO_MANY_REQUESTS,
        );
      }
      throw new UnauthorizedException(`Invalid OTP. ${remaining} attempt(s) remaining.`);
    }

    await this.otpRepository.markUsed(normalizedEmail);

    let user = await this.usersRepository.findByEmail(normalizedEmail);

    if (!user) {
      const roles = determineRoles(normalizedEmail);
      user = await this.usersRepository.create({
        email: normalizedEmail,
        name: normalizedEmail.split('@')[0],
        interests: [],
        preferredLanguages: [],
        roles
      });
    } else if (!user.roles || user.roles.length === 0 || (user.roles.length === 1 && user.roles[0] === 'user')) {
      const roles = determineRoles(normalizedEmail);
      if (roles.length > 1 || (roles[0] !== 'user')) {
        user = await this.usersRepository.updateRoles(user.id, roles);
      }
    }

    const jwtSecret = process.env.JWT_SECRET;
    if (!jwtSecret) {
      throw new Error('JWT_SECRET is not configured');
    }

    const roles = user.roles ?? ['user'];
    const accessToken = sign(
      { sub: user.id, roles },
      jwtSecret,
      this.accessTokenSignOptions()
    );

    const rawRefresh = randomBytes(48).toString('hex');
    const refreshTokenHash = hashRefreshToken(rawRefresh);

    await this.otpRepository.createSession(user.id, refreshTokenHash, deviceName ?? null, REFRESH_TOKEN_TTL_SECONDS);

    return {
      accessToken,
      refreshToken: rawRefresh,
      expiresIn: 900
    };
  }

  async refreshToken(rawRefreshToken: string): Promise<AuthTokens> {
    const refreshTokenHash = hashRefreshToken(rawRefreshToken);
    const session = await this.otpRepository.findSessionByRefreshTokenHash(refreshTokenHash);

    if (!session) {
      throw new UnauthorizedException('Invalid or expired refresh token');
    }

    const user = await this.usersRepository.findById(session.userId);
    if (!user) {
      throw new UnauthorizedException('User not found');
    }

    const jwtSecret = process.env.JWT_SECRET;
    if (!jwtSecret) {
      throw new Error('JWT_SECRET is not configured');
    }

    const roles = user.roles ?? ['user'];
    const accessToken = sign(
      { sub: session.userId, roles },
      jwtSecret,
      this.accessTokenSignOptions()
    );

    const newRawRefresh = randomBytes(48).toString('hex');
    const newHash = hashRefreshToken(newRawRefresh);

    await this.otpRepository.revokeSession(session.id);
    await this.otpRepository.createSession(session.userId, newHash, null, REFRESH_TOKEN_TTL_SECONDS);

    return {
      accessToken,
      refreshToken: newRawRefresh,
      expiresIn: 900
    };
  }

  async logout(userId: string, sessionId?: string): Promise<void> {
    if (sessionId) {
      await this.otpRepository.revokeSession(sessionId);
    } else {
      await this.otpRepository.revokeAllSessions(userId);
    }
  }

  private accessTokenSignOptions(): SignOptions {
    return {
      expiresIn: ACCESS_TOKEN_TTL,
      issuer: process.env.JWT_ISSUER ?? process.env.AUTH_ISSUER ?? 'nexvaani-auth',
      audience: process.env.JWT_AUDIENCE ?? process.env.AUTH_AUDIENCE ?? 'nexvaani-api'
    };
  }
}
