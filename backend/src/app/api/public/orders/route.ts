import { NextRequest, NextResponse } from 'next/server';
import { connectToDatabase, isMongoConfigured } from '@/lib/mongodb';
import { Order } from '@/models/Order';
import { Customer } from '@/models/Customer';
import { AnalyticsEvent } from '@/models/AnalyticsEvent';
import { checkRateLimit, getClientIp } from '@/lib/rate-limit';
import { notifyResourceChanged } from '@/lib/site-sync';

export async function POST(req: NextRequest) {
  const ip = getClientIp(req);
  const limit = checkRateLimit(`public-order:${ip}`, 30, 60 * 1000);
  if (!limit.allowed) {
    return NextResponse.json(
      { error: 'Too many order submissions. Please wait a moment.' },
      { status: 429, headers: { 'Retry-After': String(limit.retryAfterSec) } }
    );
  }

  try {
    const body = await req.json();
    const orderNumber = String(body.orderRef || body.orderNumber || `KSR-${Date.now()}`)
      .trim()
      .slice(0, 80);
    const customerName = String(body.customerName || 'App Customer').trim().slice(0, 120);
    const customerPhone = String(body.customerPhone || '').trim().slice(0, 30);
    const deliveryAddress = String(body.deliveryAddress || '').trim().slice(0, 300);
    const paymentMethod = String(body.paymentMethod || 'WhatsApp').trim().slice(0, 40);
    const totalAmount = Math.max(0, Number(body.totalAmount || 0));
    const rawItems = Array.isArray(body.items) ? body.items : [];

    const items = rawItems
      .map((it: Record<string, unknown>) => {
        const qty = Math.max(1, Math.floor(Number(it.quantity || 1)));
        const unitPrice = Math.max(0, Number(it.unitPrice || 0));
        return {
          productSlug: String(it.slug || it.productSlug || '').slice(0, 80),
          productName: String(it.title || it.productName || 'Coconut Product').slice(0, 160),
          variant: String(it.variant || '').slice(0, 60),
          quantity: qty,
          unitPrice,
          total: Number((qty * unitPrice).toFixed(2)),
        };
      })
      .slice(0, 50);

    if (!isMongoConfigured()) {
      return NextResponse.json({ ok: true, saved: false, orderNumber });
    }

    await connectToDatabase();

    const existing = await Order.findOne({ orderNumber }).lean();
    if (existing) {
      return NextResponse.json({ ok: true, saved: true, orderNumber, duplicate: true });
    }

    const created = await Order.create({
      orderNumber,
      source: paymentMethod.toUpperCase() === 'UPI' ? 'upi' : 'app',
      customerName: customerName || 'App Customer',
      customerPhone,
      deliveryAddress,
      items,
      subtotal: totalAmount,
      totalAmount,
      paymentStatus: paymentMethod.toUpperCase() === 'UPI' ? 'paid' : 'pending',
      paymentMethod,
      status: 'pending',
      notes: String(body.notes || '').slice(0, 300),
    });

    if (customerPhone) {
      await Customer.findOneAndUpdate(
        { phone: customerPhone },
        {
          $set: {
            name: customerName || 'App Customer',
            ...(deliveryAddress ? { address: deliveryAddress } : {}),
          },
          $inc: { totalOrders: 1, totalSpent: totalAmount },
          $setOnInsert: { phone: customerPhone, segment: 'retail' },
        },
        { upsert: true }
      );
    }

    await AnalyticsEvent.create({
      type: 'app_order',
      path: '/app/orders',
      label: `${orderNumber} (${paymentMethod})`,
      device: 'mobile',
      referrer: 'flutter_app',
      sessionId: customerPhone || orderNumber,
    });

    notifyResourceChanged('orders', 'create');
    notifyResourceChanged('customers', 'update');

    return NextResponse.json(
      { ok: true, saved: true, id: created._id, orderNumber: created.orderNumber },
      { status: 201 }
    );
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Failed to save order';
    return NextResponse.json({ error: message }, { status: 500 });
  }
}
