import { PaymentOrder } from '@/models/PaymentOrder';
import { makeItemHandlers } from '@/lib/crud-handlers';

export const { PATCH, DELETE } = makeItemHandlers(PaymentOrder);
