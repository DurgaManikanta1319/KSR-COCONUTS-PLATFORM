import { FestivalBanner } from '@/models/FestivalBanner';
import { makeCollectionHandlers } from '@/lib/crud-handlers';

export const { GET, POST } = makeCollectionHandlers(FestivalBanner, { sortOrder: 1, createdAt: -1 });
