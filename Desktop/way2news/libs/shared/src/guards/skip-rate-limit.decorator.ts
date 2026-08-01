import { SetMetadata } from '@nestjs/common';
import { SKIP_RATE_LIMIT_KEY } from '../auth/auth.constants';

export const SkipRateLimit = () => SetMetadata(SKIP_RATE_LIMIT_KEY, true);
