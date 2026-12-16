import { Product } from '@/models/Product';
import { makeCollectionHandlers } from '@/lib/crud-handlers';

export const { GET, POST } = makeCollectionHandlers(Product, { sortOrder: 1, createdAt: 1 });
