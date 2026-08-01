export interface AuthenticatedUser {
  sub: string;
  roles: string[];
  email?: string;
  userId?: string;
}

export interface JwtClaims {
  sub: string;
  email?: string;
  roles?: string[];
  realm_access?: { roles?: string[] };
  iss?: string;
  aud?: string | string[];
  exp?: number;
  nbf?: number;
  iat?: number;
  jti?: string;
}

export interface JwtValidationOptions {
  issuer?: string;
  audience?: string | string[];
  requireExpiration?: boolean;
  requireNotBefore?: boolean;
  clockSkewSeconds?: number;
}
