import { Invoice } from '@/models/Invoice';
import { makeCollectionHandlers } from '@/lib/crud-handlers';

export const { GET, POST } = makeCollectionHandlers(Invoice, { createdAt: -1 });
