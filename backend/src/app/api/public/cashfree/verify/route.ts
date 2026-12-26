import { NextRequest, NextResponse } from 'next/server';
import { connectToDatabase, isMongoConfigured } from '@/lib/mongodb';
import { fetchCashfreeOrder } from '@/lib/cashfree';
import { PaymentOrder } from '@/models/PaymentOrder';
import { notifyResourceChanged } from '@/lib/site-sync';

async function verifyOrder(orderId: string) {
  const cf = await fetchCashfreeOrder(orderId);
  const paid = cf.orderStatus.toUpperCase() === 'PAID';

  if (paid && isMongoConfigured()) {
    await connectToDatabase();
    await PaymentOrder.findOneAndUpdate(
      { gatewayOrderId: orderId },
      {
        $set: {
          status: 'verified',
          utrNumber: cf.cfOrderId || orderId,
          notes: `Cashfree ${cf.env} verified PAID (₹${cf.orderAmount})`,
        },
      }
    );
    notifyResourceChanged('payments', 'cashfree_verified');
  }

  return {
    paid,
    orderId: cf.orderId,
    orderStatus: cf.orderStatus,
    amount: cf.orderAmount,
    env: cf.env,
  };
}

export async function POST(req: NextRequest) {
  try {
    const body = await req.json();
    const orderId = String(body.orderId || '').trim();
    if (!orderId) {
      return NextResponse.json({ error: 'orderId is required' }, { status: 400 });
    }
    const result = await verifyOrder(orderId);
    return NextResponse.json(result);
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Verification failed';
    return NextResponse.json({ error: message }, { status: 500 });
  }
}

export async function GET(req: NextRequest) {
  try {
    const orderId = req.nextUrl.searchParams.get('orderId')?.trim() || '';
    if (!orderId) {
      return NextResponse.json({ error: 'orderId is required' }, { status: 400 });
    }
    const result = await verifyOrder(orderId);
    return NextResponse.json(result);
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Verification failed';
    return NextResponse.json({ error: message }, { status: 500 });
  }
}
