export const IS_PUBLIC_KEY = 'isPublic';
export const ROLES_KEY = 'roles';
export const SKIP_RATE_LIMIT_KEY = 'skipRateLimit';

export const AUTH_EVENTS = {
  USER_REGISTERED: 'user.registered',
  USER_LOGIN: 'user.login',
  USER_LOGOUT: 'user.logout',
  USER_PROFILE_UPDATED: 'user.profile_updated',
  PASSWORD_RESET_REQUESTED: 'user.password_reset_requested',
  MFA_ENABLED: 'user.mfa_enabled',
} as const;

export type AuthEventName = (typeof AUTH_EVENTS)[keyof typeof AUTH_EVENTS];
