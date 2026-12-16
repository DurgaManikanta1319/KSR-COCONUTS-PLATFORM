import { FAQ } from '@/models/FAQ';
import { makeCollectionHandlers } from '@/lib/crud-handlers';

export const { GET, POST } = makeCollectionHandlers(FAQ, { sortOrder: 1, createdAt: 1 });
