import { NextRequest, NextResponse } from 'next/server';
import { connectToDatabase, isMongoConfigured } from '@/lib/mongodb';
import { verifyCashfreeWebhookSignature } from '@/lib/cashfree';
import { PaymentOrder } from '@/models/PaymentOrder';
import { notifyResourceChanged } from '@/lib/site-sync';

export async function POST(req: NextRequest) {
  try {
    const rawBody = await req.text();
    const timestamp = req.headers.get('x-webhook-timestamp') || '';
    const signature = req.headers.get('x-webhook-signature') || '';

    if (!verifyCashfreeWebhookSignature(rawBody, timestamp, signature)) {
      return NextResponse.json({ error: 'Invalid webhook signature' }, { status: 401 });
    }

    const payload = JSON.parse(rawBody) as {
      type?: string;
      data?: {
        order?: { order_id?: string; order_amount?: number };
        payment?: { cf_payment_id?: string; payment_status?: string };
      };
    };

    const orderId = payload.data?.order?.order_id || '';
    const paymentStatus = (payload.data?.payment?.payment_status || '').toUpperCase();
    const cfPaymentId = String(payload.data?.payment?.cf_payment_id || '');

    if (orderId && paymentStatus === 'SUCCESS' && isMongoConfigured()) {
      await connectToDatabase();
      await PaymentOrder.findOneAndUpdate(
        { gatewayOrderId: orderId },
        {
          $set: {
            status: 'verified',
            utrNumber: cfPaymentId || orderId,
            notes: `Cashfree webhook verified (${payload.type || 'SUCCESS'})`,
          },
        }
      );
      notifyResourceChanged('payments', 'cashfree_webhook');
    }

    return NextResponse.json({ ok: true });
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Webhook error';
    return NextResponse.json({ error: message }, { status: 500 });
  }
}
