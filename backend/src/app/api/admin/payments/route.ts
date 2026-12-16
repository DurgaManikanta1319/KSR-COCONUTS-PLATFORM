import { PaymentOrder } from '@/models/PaymentOrder';
import { makeCollectionHandlers } from '@/lib/crud-handlers';

export const { GET, POST } = makeCollectionHandlers(PaymentOrder, { createdAt: -1 });
