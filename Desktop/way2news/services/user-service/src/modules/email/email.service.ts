import { Injectable, Logger } from '@nestjs/common';
import * as nodemailer from 'nodemailer';

export interface SendEmailOptions {
  to: string;
  subject: string;
  html: string;
}

@Injectable()
export class EmailService {
  private readonly logger = new Logger(EmailService.name);
  private transporter: nodemailer.Transporter | null = null;

  constructor() {
    this.initializeTransporter();
  }

  private initializeTransporter(): void {
    const provider = process.env.OTP_EMAIL_PROVIDER;

    if (!provider) {
      if (process.env.NODE_ENV === 'production') {
        throw new Error('OTP_EMAIL_PROVIDER is required in production');
      }
      this.logger.warn('OTP_EMAIL_PROVIDER not configured — real email sending disabled');
      return;
    }

    if (provider === 'smtp') {
      this.requireConfig([
        'OTP_EMAIL_HOST',
        'OTP_EMAIL_AUTH_USER',
        'OTP_EMAIL_AUTH_PASS',
        'OTP_EMAIL_FROM',
      ]);
      this.transporter = nodemailer.createTransport({
        host: process.env.OTP_EMAIL_HOST,
        port: Number(process.env.OTP_EMAIL_PORT) || 587,
        secure: process.env.OTP_EMAIL_SECURE === 'true',
        auth: {
          user: process.env.OTP_EMAIL_AUTH_USER,
          pass: process.env.OTP_EMAIL_AUTH_PASS,
        },
      });
      this.logger.log('Email transporter initialized (SMTP)');
    } else if (provider === 'sendgrid') {
      this.requireConfig(['OTP_EMAIL_API_KEY', 'OTP_EMAIL_FROM']);
      // SendGrid uses SMTP or API; use SMTP wrapper for simplicity
      this.transporter = nodemailer.createTransport({
        host: 'smtp.sendgrid.net',
        port: 587,
        secure: false,
        auth: {
          user: 'apikey',
          pass: process.env.OTP_EMAIL_API_KEY,
        },
      });
      this.logger.log('Email transporter initialized (SendGrid)');
    } else if (provider === 'ses') {
      this.requireConfig([
        'OTP_EMAIL_SES_ENDPOINT',
        'OTP_EMAIL_AUTH_USER',
        'OTP_EMAIL_AUTH_PASS',
        'OTP_EMAIL_FROM',
      ]);
      this.transporter = nodemailer.createTransport({
        host: process.env.OTP_EMAIL_SES_ENDPOINT,
        port: Number(process.env.OTP_EMAIL_PORT) || 587,
        secure: process.env.OTP_EMAIL_SECURE === 'true',
        auth: {
          user: process.env.OTP_EMAIL_AUTH_USER,
          pass: process.env.OTP_EMAIL_AUTH_PASS,
        },
      });
      this.logger.log('Email transporter initialized (AWS SES)');
    } else {
      if (process.env.NODE_ENV === 'production') {
        throw new Error(`Unsupported OTP_EMAIL_PROVIDER: ${provider}`);
      }
      this.logger.warn(`Unknown OTP_EMAIL_PROVIDER: ${provider} — real email sending disabled`);
    }
  }

  async sendEmail(options: SendEmailOptions): Promise<void> {
    if (!this.transporter) {
      throw new Error('Email provider is not configured');
    }

    const from = process.env.OTP_EMAIL_FROM ?? 'noreply@way2news.example';

    try {
      await this.transporter.sendMail({
        from,
        to: options.to,
        subject: options.subject,
        html: options.html,
      });
      this.logger.log(`Email sent to ${this.maskEmail(options.to)}`);
    } catch (error) {
      this.logger.error(
        `Failed to send email to ${this.maskEmail(options.to)}: ${
          error instanceof Error ? error.message : 'unknown provider error'
        }`,
      );
      throw error;
    }
  }

  async sendOtpEmail(email: string, otpCode: string): Promise<void> {
    const html = `
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <style>
    body { font-family: Arial, sans-serif; background-color: #f4f4f4; margin: 0; padding: 20px; }
    .container { background: white; border-radius: 8px; padding: 30px; max-width: 400px; margin: 0 auto; }
    .otp { font-size: 32px; font-weight: bold; letter-spacing: 8px; text-align: center; color: #1a73e8; margin: 20px 0; }
    .footer { font-size: 12px; color: #888; text-align: center; margin-top: 20px; }
  </style>
</head>
<body>
  <div class="container">
    <h2>Your Way2News Verification Code</h2>
    <p>Enter the following code to verify your email address:</p>
    <div class="otp">${otpCode}</div>
    <p>This code expires in 10 minutes. If you didn't request this, please ignore this email.</p>
    <div class="footer">Way2News — Your local news, your language</div>
  </div>
</body>
</html>
`;

    await this.sendEmail({
      to: email,
      subject: 'Your Way2News verification code',
      html,
    });
  }

  private requireConfig(keys: string[]): void {
    const missing = keys.filter((key) => !process.env[key]?.trim());
    if (missing.length > 0) {
      throw new Error(
        `Missing email configuration: ${missing.join(', ')}`,
      );
    }
  }

  private maskEmail(email: string): string {
    const separator = email.lastIndexOf('@');
    if (separator <= 0) return '***';
    return `${email.slice(0, 2)}***${email.slice(separator)}`;
  }
}
