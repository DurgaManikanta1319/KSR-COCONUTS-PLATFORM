import { GalleryItem } from '@/models/GalleryItem';
import { makeItemHandlers } from '@/lib/crud-handlers';

export const { PATCH, DELETE } = makeItemHandlers(GalleryItem);
