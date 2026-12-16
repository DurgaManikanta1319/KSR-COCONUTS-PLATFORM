import { NextRequest, NextResponse } from 'next/server';
import { connectToDatabase, isMongoConfigured } from '@/lib/mongodb';
import { PaymentOrder } from '@/models/PaymentOrder';

export async function POST(req: NextRequest) {
  try {
    const body = await req.json();
    const orderRef = String(body.orderRef || `KSR-UPI-${Date.now()}`).trim();
    const productName = String(body.productName || '').trim();
    const quantity = Number(body.quantity || 1);
    const unitPrice = Number(body.unitPrice || 0);
    const totalAmount = Number(body.totalAmount || quantity * unitPrice);
    const upiId = String(body.upiId || '9989152333@ybl').trim();

    if (!productName || totalAmount <= 0) {
      return NextResponse.json(
        { error: 'Valid product and amount are required' },
        { status: 400 }
      );
    }

    if (!isMongoConfigured()) {
      return NextResponse.json({ ok: true, saved: false, orderRef });
    }

    await connectToDatabase();
    const created = await PaymentOrder.create({
      orderRef,
      productSlug: String(body.productSlug || ''),
      productName,
      unitPrice,
      quantity,
      totalAmount,
      upiId,
      customerName: String(body.customerName || 'Storefront Customer').trim(),
      customerPhone: String(body.customerPhone || '').trim(),
      utrNumber: String(body.utrNumber || '').trim(),
      status: 'pending_verification',
      notes: String(body.notes || ''),
    });

    return NextResponse.json(
      { ok: true, saved: true, id: created._id, orderRef: created.orderRef },
      { status: 201 }
    );
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Failed to record payment';
    return NextResponse.json({ error: message }, { status: 500 });
  }
}
