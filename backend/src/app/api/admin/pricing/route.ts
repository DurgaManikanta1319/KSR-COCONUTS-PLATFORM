import { NextRequest, NextResponse } from 'next/server';
import mongoose from 'mongoose';
import { requireAdminAndDb } from '@/lib/admin-api';
import { notifyResourceChanged, recordAuditLog } from '@/lib/site-sync';
import { Product } from '@/models/Product';
import { PriceHistory } from '@/models/PriceHistory';
import { PushNotification } from '@/models/PushNotification';

export async function GET() {
  const auth = await requireAdminAndDb();
  if (!auth.ok) return auth.response;

  try {
    const [products, history] = await Promise.all([
      Product.find()
        .select('slug title price retailPrice wholesalePrice discountPercent scheduledPrice stock')
        .sort({ sortOrder: 1, createdAt: 1 })
        .lean(),
      PriceHistory.find().sort({ createdAt: -1 }).limit(50).lean(),
    ]);

    return NextResponse.json({ products, history });
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Failed to load pricing';
    return NextResponse.json({ error: message }, { status: 500 });
  }
}

export async function POST(req: NextRequest) {
  const auth = await requireAdminAndDb();
  if (!auth.ok) return auth.response;

  try {
    const body = await req.json();
    const {
      productId,
      price,
      retailPrice,
      wholesalePrice,
      discountPercent,
      reason,
      scheduledPrice,
      notifyPriceDrop,
    } = body;

    if (!productId || !mongoose.isValidObjectId(productId)) {
      return NextResponse.json({ error: 'Valid productId is required' }, { status: 400 });
    }

    const product = await Product.findById(productId);
    if (!product) {
      return NextResponse.json({ error: 'Product not found' }, { status: 404 });
    }

    const oldPrice = product.price;
    const oldRetailPrice = Number(product.retailPrice || 0);
    const oldWholesalePrice = Number(product.wholesalePrice || 0);

    const nextRetail = Number(retailPrice ?? oldRetailPrice);
    const nextWholesale = Number(wholesalePrice ?? oldWholesalePrice);
    const nextDiscount = Math.min(90, Math.max(0, Number(discountPercent ?? product.discountPercent ?? 0)));
    const nextPriceStr = String(price || product.price).trim();

    product.price = nextPriceStr;
    product.retailPrice = nextRetail;
    product.wholesalePrice = nextWholesale;
    product.discountPercent = nextDiscount;
    if (scheduledPrice && typeof scheduledPrice === 'object') {
      product.scheduledPrice = {
        price: Number(scheduledPrice.price || 0),
        effectiveAt: String(scheduledPrice.effectiveAt || ''),
        applied: Boolean(scheduledPrice.applied),
      };
    }

    await product.save();

    const historyEntry = await PriceHistory.create({
      productId: String(product._id),
      productName: product.title.en,
      oldPrice,
      newPrice: nextPriceStr,
      oldRetailPrice,
      newRetailPrice: nextRetail,
      oldWholesalePrice,
      newWholesalePrice: nextWholesale,
      reason: String(reason || 'Admin price update').slice(0, 200),
      changedBy: auth.session.email,
    });

    if (notifyPriceDrop) {
      await PushNotification.create({
        title: `Price Drop: ${product.title.en}`,
        message: `${product.title.en} is now available at ${nextPriceStr}!`,
        target: 'all',
        type: 'price_drop',
        sentBy: auth.session.email,
      });
    }

    notifyResourceChanged('products', 'update');
    recordAuditLog({
      actorEmail: auth.session.email,
      actorRole: auth.session.role,
      action: 'update',
      resource: 'pricing',
      resourceId: String(product._id),
      summary: `Updated price for ${product.title.en}: ${oldPrice} → ${nextPriceStr}`,
    });

    return NextResponse.json({ product, historyEntry });
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Failed to update price';
    return NextResponse.json({ error: message }, { status: 400 });
  }
}
