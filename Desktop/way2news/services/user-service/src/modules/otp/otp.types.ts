export type OtpRecord = {
  id: string;
  email: string;
  hashedOtp: string;
  expiresAt: string;
  attempts: number;
  maxAttempts: number;
  createdAt: string;
};

export type OtpVerificationResult = {
  userId: string;
  isNewUser: boolean;
};

export type UserSessionRecord = {
  id: string;
  userId: string;
  deviceName: string | null;
  refreshTokenHash: string;
  expiresAt: string;
  createdAt: string;
};

export type AuthTokens = {
  accessToken: string;
  refreshToken: string;
  expiresIn: number;
};
