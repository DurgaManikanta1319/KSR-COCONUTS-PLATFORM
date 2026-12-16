import { Customer } from '@/models/Customer';
import { makeItemHandlers } from '@/lib/crud-handlers';

export const { PATCH, DELETE } = makeItemHandlers(Customer);
