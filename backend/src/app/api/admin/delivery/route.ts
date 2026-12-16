import { DeliveryZone } from '@/models/DeliveryZone';
import { makeCollectionHandlers } from '@/lib/crud-handlers';

export const { GET, POST } = makeCollectionHandlers(DeliveryZone, { sortOrder: 1, createdAt: 1 });
