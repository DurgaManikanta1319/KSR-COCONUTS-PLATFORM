import { FAQ } from '@/models/FAQ';
import { makeItemHandlers } from '@/lib/crud-handlers';

export const { PATCH, DELETE } = makeItemHandlers(FAQ);
