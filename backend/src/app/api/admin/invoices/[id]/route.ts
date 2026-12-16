import { Invoice } from '@/models/Invoice';
import { makeItemHandlers } from '@/lib/crud-handlers';

export const { PATCH, DELETE } = makeItemHandlers(Invoice);
