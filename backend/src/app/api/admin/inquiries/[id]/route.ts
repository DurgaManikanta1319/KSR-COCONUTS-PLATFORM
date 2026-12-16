import { Inquiry } from '@/models/Inquiry';
import { makeItemHandlers } from '@/lib/crud-handlers';

export const { PATCH, DELETE } = makeItemHandlers(Inquiry);
