import { NextRequest } from 'next/server';
import { Product } from '@/models/Product';
import { MessageTemplate } from '@/models/MessageTemplate';
import { PushNotification } from '@/models/PushNotification';
import { makeItemHandlers } from '@/lib/crud-handlers';
import { sendFcmPushNotification } from '@/lib/fcm';
import { notifyResourceChanged } from '@/lib/site-sync';
import { renderTemplateText } from '@/messaging/auto-dispatcher';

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
        const tpl = await MessageTemplate.findOne({ key: 'products_back_in_stock' }).lean().catch(() => null);
        const title = tpl
          ? renderTemplateText(tpl.title, { product_name: productName })
          : `Back in Stock: ${productName}! 🥥`;
        const message = tpl
          ? renderTemplateText(tpl.message, { product_name: productName })
          : `${productName} is back in stock! You can order it now in the KSR COCONUTS app.`;

        await PushNotification.create({
          title,
          message,
          target: 'all',
          type: 'promo',
          sentBy: 'Back-in-Stock Auto-Alert',
          status: 'sent',
        });

        void sendFcmPushNotification({
          title,
          body: message,
          type: 'promo',
          target: 'all',
        }).catch(() => {});

        notifyResourceChanged('notifications', 'back_in_stock');
      }
    } catch {
      // Non-fatal: product update already succeeded
    }
  }

  return res;
}
