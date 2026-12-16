import { NextRequest, NextResponse } from 'next/server';
import { requireAdminAndDb } from '@/lib/admin-api';
import { notifyResourceChanged, recordAuditLog } from '@/lib/site-sync';
import { Order } from '@/models/Order';
import { Customer } from '@/models/Customer';

export async function GET(req: NextRequest) {
  const auth = await requireAdminAndDb();
  if (!auth.ok) return auth.response;

  try {
    const status = req.nextUrl.searchParams.get('status');
    const filter: Record<string, unknown> = {};
    if (status && status !== 'all') filter.status = status;

    const items = await Order.find(filter).sort({ createdAt: -1 }).limit(200).lean();
    return NextResponse.json({ items });
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Failed to load orders';
    return NextResponse.json({ error: message }, { status: 500 });
  }
}

export async function POST(req: NextRequest) {
  const auth = await requireAdminAndDb();
  if (!auth.ok) return auth.response;

  try {
    const body = await req.json();
    const orderNumber = String(
      body.orderNumber || `KSR-ORD-${Date.now().toString().slice(-6)}`
    ).trim();

    const created = await Order.create({
      orderNumber,
      source: body.source || 'admin',
      customerName: String(body.customerName || '').trim(),
      customerPhone: String(body.customerPhone || '').trim(),
      customerEmail: String(body.customerEmail || '').trim(),
      deliveryAddress: String(body.deliveryAddress || '').trim(),
      pinCode: String(body.pinCode || '').trim(),
      deliveryZone: String(body.deliveryZone || '').trim(),
      assignedDriver: String(body.assignedDriver || '').trim(),
      deliveryStatus: body.deliveryStatus || 'unassigned',
      items: Array.isArray(body.items) ? body.items : [],
      subtotal: Number(body.subtotal || 0),
      discountAmount: Number(body.discountAmount || 0),
      deliveryCharge: Number(body.deliveryCharge || 0),
      totalAmount: Number(body.totalAmount || 0),
      paymentStatus: body.paymentStatus || 'pending',
      paymentMethod: String(body.paymentMethod || 'UPI / QR'),
      utrNumber: String(body.utrNumber || ''),
      status: body.status || 'pending',
      notes: String(body.notes || ''),
    });

    if (created.customerPhone) {
      void Customer.findOneAndUpdate(
        { phone: created.customerPhone },
        {
          $setOnInsert: {
            name: created.customerName,
            phone: created.customerPhone,
            email: created.customerEmail,
            address: created.deliveryAddress,
            pinCode: created.pinCode,
          },
          $inc: { totalOrders: 1, totalSpent: Number(created.totalAmount || 0) },
        },
        { upsert: true }
      ).catch(() => {});
    }

    notifyResourceChanged('orders', 'create');
    recordAuditLog({
      actorEmail: auth.session.email,
      actorRole: auth.session.role,
      action: 'create',
      resource: 'orders',
      resourceId: String(created._id),
      summary: `Created order ${created.orderNumber} (₹${created.totalAmount})`,
    });

    return NextResponse.json({ item: created }, { status: 201 });
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Failed to create order';
    return NextResponse.json({ error: message }, { status: 400 });
  }
}
