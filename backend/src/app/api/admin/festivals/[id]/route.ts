import { FestivalBanner } from '@/models/FestivalBanner';
import { makeItemHandlers } from '@/lib/crud-handlers';

export const { PATCH, DELETE } = makeItemHandlers(FestivalBanner);
