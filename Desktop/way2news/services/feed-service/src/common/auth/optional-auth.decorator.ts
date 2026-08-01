import { SetMetadata } from '@nestjs/common';
import { IS_OPTIONAL_AUTH_KEY } from './auth.constants';

/**
 * Marks a route as accessible to both guests and authenticated callers.
 * Unlike `@Public()`, the guard still verifies a bearer token when one is
 * sent, populating `req.user` — a missing token falls through as a guest,
 * but an invalid/expired one is still rejected.
 */
export const OptionalAuth = () => SetMetadata(IS_OPTIONAL_AUTH_KEY, true);
