import { DeliveryZone } from '@/models/DeliveryZone';
import { makeItemHandlers } from '@/lib/crud-handlers';

export const { PATCH, DELETE } = makeItemHandlers(DeliveryZone);
