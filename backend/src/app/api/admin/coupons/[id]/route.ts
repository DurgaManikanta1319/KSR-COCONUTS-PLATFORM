import { Coupon } from '@/models/Coupon';
import { makeItemHandlers } from '@/lib/crud-handlers';

export const { PATCH, DELETE } = makeItemHandlers(Coupon);
