import { NextRequest } from 'next/server';
import { Product } from '@/models/Product';
import { SiteSettings } from '@/models/SiteSettings';
import { makeItemHandlers } from '@/lib/crud-handlers';
import { notifyResourceChanged } from '@/lib/site-sync';

const { PATCH: basePatch, DELETE } = makeItemHandlers(Product);

export { DELETE };

export async function PATCH(
  req: NextRequest,
  context: { params: Promise<{ id: string }> }
) {
  const { id } = await context.params;
  const previous = await Product.findById(id).lean().catch(() => null);
  const res = await basePatch(req, { params: Promise.resolve({ id }) });

  if (res.status === 200 && previous) {
    try {
      const updated = await Product.findById(id).lean();
      const wasOutOfStock = !previous.stock || (previous.stockQty ?? 1) <= 0;
      const isNowInStock = Boolean(updated && updated.stock && (updated.stockQty ?? 1) > 0);

      if (updated && wasOutOfStock && isNowInStock) {
        const productName = updated.title?.en || updated.slug || 'Fresh Coconuts';

        // Automatically activate the Restock Announcement Banner across app & web
        await SiteSettings.findOneAndUpdate(
          { key: 'global' },
          {
            $set: {
              'announcementModal.enabled': true,
              'announcementModal.titleEn': `Fresh Batch Restocked! 🥥`,
              'announcementModal.titleTe': `తాజా బ్యాచ్ మళ్లీ స్టాక్‌లో ఉంది! 🥥`,
              'announcementModal.bodyEn': `${productName} is freshly restocked from our 5:30 AM Ethakota harvest. Order now!`,
              'announcementModal.bodyTe': `${productName} తాజాగా అందుబాటులోకి వచ్చింది. ఇప్పుడే ఆర్డర్ చేయండి!`,
              'announcementModal.ctaEn': 'Shop Fresh Batch',
              'announcementModal.ctaTe': 'ఇప్పుడే కొనండి',
            },
          },
          { upsert: true }
        );

        notifyResourceChanged('settings', 'restock_banner');
      }
    } catch {
      // Non-fatal: product update already succeeded
    }
  }

  return res;
}
