import { Review } from '@/models/Review';
import { makeCollectionHandlers } from '@/lib/crud-handlers';

export const { GET, POST } = makeCollectionHandlers(Review, { sortOrder: 1, createdAt: -1 });
