import { Product } from '@/models/Product';
import { makeItemHandlers } from '@/lib/crud-handlers';

export const { PATCH, DELETE } = makeItemHandlers(Product);
