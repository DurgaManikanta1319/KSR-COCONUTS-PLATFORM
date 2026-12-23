import { NextRequest, NextResponse } from 'next/server';
import { connectToDatabase, isMongoConfigured } from '@/lib/mongodb';
import { PaymentOrder } from '@/models/PaymentOrder';
import { Customer } from '@/models/Customer';
import { SiteSettings } from '@/models/SiteSettings';
import { Product } from '@/models/Product';
import { DEFAULT_SITE_SETTINGS } from '@/lib/seed-defaults';
import { checkRateLimit, getClientIp } from '@/lib/rate-limit';
import { notifyResourceChanged } from '@/lib/site-sync';

function extractNumericPrice(priceLabel: string): number {
  const match = priceLabel.match(/(\d+(?:\.\d+)?)/);
  return match ? Number(match[1]) : 0;
}

export async function POST(req: NextRequest) {
  const ip = getClientIp(req);
  const limit = checkRateLimit(`payment:${ip}`, 20, 60 * 1000);
  if (!limit.allowed) {
    return NextResponse.json(
      { error: 'Too many payment submissions. Please wait a moment.' },
      { status: 429, headers: { 'Retry-After': String(limit.retryAfterSec) } }
    );
  }

  try {
    const body = await req.json();
    const orderRef = String(body.orderRef || `KSR-UPI-${Date.now()}`).trim().slice(0, 80);
    const productSlug = String(body.productSlug || '').trim().slice(0, 80);
    const productName = String(body.productName || '').trim().slice(0, 160);
    const quantity = Math.floor(Number(body.quantity || 1));
    let unitPrice = Number(body.unitPrice || 0);

    if (!productName || !Number.isFinite(quantity) || quantity < 1 || !Number.isFinite(unitPrice) || unitPrice < 0) {
      return NextResponse.json(
        { error: 'Valid product, quantity, and amount are required' },
        { status: 400 }
      );
    }

    if (!isMongoConfigured()) {
      return NextResponse.json({ ok: true, saved: false, orderRef });
    }

    await connectToDatabase();

    // Always enforce authoritative UPI ID from SiteSettings rather than trusting client body
    const [settings, catalogProduct] = await Promise.all([
      SiteSettings.findOne({ key: 'default' }).select('upi.upiId').lean(),
      productSlug ? Product.findOne({ slug: productSlug }).select('price title').lean() : null,
    ]);

    const upiId = settings?.upi?.upiId || DEFAULT_SITE_SETTINGS.upi.upiId;
    let notes = String(body.notes || '').slice(0, 500);

    if (catalogProduct) {
      const catalogPrice = extractNumericPrice(catalogProduct.price);
      if (catalogPrice > 0 && Math.abs(catalogPrice - unitPrice) > 0.01) {
        notes = `${notes ? `${notes} | ` : ''}[Price mismatch: client ₹${unitPrice}, catalog ₹${catalogPrice}]`;
        unitPrice = catalogPrice;
      }
    }

    const totalAmount = Number((quantity * unitPrice).toFixed(2));
    if (totalAmount <= 0) {
      return NextResponse.json(
        { error: 'Valid positive total amount is required' },
        { status: 400 }
      );
    }

    const created = await PaymentOrder.create({
      orderRef,
      productSlug,
      productName,
      unitPrice,
      quantity,
      totalAmount,
      upiId,
      customerName: String(body.customerName || 'Storefront Customer').trim().slice(0, 120),
      customerPhone: String(body.customerPhone || '').trim().slice(0, 30),
      utrNumber: String(body.utrNumber || '').trim().slice(0, 60),
      status: 'pending_verification',
      notes,
    });

    if (created.customerPhone) {
      await Customer.findOneAndUpdate(
        { phone: created.customerPhone },
        {
          $set: { name: created.customerName },
          $inc: { totalOrders: 1, totalSpent: totalAmount },
          $setOnInsert: { phone: created.customerPhone, segment: 'retail' },
        },
        { upsert: true }
      );
      notifyResourceChanged('customers', 'update');
    }

    notifyResourceChanged('payments', 'create');

    return NextResponse.json(
      { ok: true, saved: true, id: created._id, orderRef: created.orderRef },
      { status: 201 }
    );
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Failed to record payment';
    return NextResponse.json({ error: message }, { status: 500 });
  }
}
