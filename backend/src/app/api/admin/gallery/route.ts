import { GalleryItem } from '@/models/GalleryItem';
import { makeCollectionHandlers } from '@/lib/crud-handlers';

export const { GET, POST } = makeCollectionHandlers(GalleryItem, { sortOrder: 1, createdAt: 1 });
