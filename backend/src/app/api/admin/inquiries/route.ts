import { Inquiry } from '@/models/Inquiry';
import { makeCollectionHandlers } from '@/lib/crud-handlers';

export const { GET, POST } = makeCollectionHandlers(Inquiry, { createdAt: -1 });
