import { Coupon } from '@/models/Coupon';
import { makeCollectionHandlers } from '@/lib/crud-handlers';

export const { GET, POST } = makeCollectionHandlers(Coupon, { createdAt: -1 });
