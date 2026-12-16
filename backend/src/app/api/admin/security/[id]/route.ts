import { AdminUser } from '@/models/AdminUser';
import { makeItemHandlers } from '@/lib/crud-handlers';

export const { PATCH, DELETE } = makeItemHandlers(AdminUser);
