import { NextRequest, NextResponse } from 'next/server';
import { connectToDatabase, isMongoConfigured } from '@/lib/mongodb';
import { createCashfreeOrder, getCashfreeConfig } from '@/lib/cashfree';
import { PaymentOrder } from '@/models/PaymentOrder';
import { checkRateLimit, getClientIp } from '@/lib/rate-limit';
import { notifyResourceChanged } from '@/lib/site-sync';

export async function POST(req: NextRequest) {
  const ip = getClientIp(req);
  const limit = checkRateLimit(`cashfree-create:${ip}`, 30, 60 * 1000);
  if (!limit.allowed) {
    return NextResponse.json(
      { error: 'Too many requests. Please wait a moment.' },
      { status: 429, headers: { 'Retry-After': String(limit.retryAfterSec) } }
    );
  }

  const cfg = getCashfreeConfig();
  if (!cfg) {
    return NextResponse.json(
      {
        configured: false,
        error: 'Cashfree gateway keys are not configured yet. Please use UPI QR or WhatsApp.',
      },
      { status: 503 }
    );
  }

  try {
    const body = await req.json();
    const orderRef =
      String(body.orderRef || '').trim() || `KSR${Date.now().toString().slice(-6)}`;
    const productSlug = String(body.productSlug || 'tender').trim();
    const productName = String(body.productName || 'KSR Coconuts Order').trim().slice(0, 160);
    const totalAmount = Number(body.totalAmount || 0);
    const quantity = Math.max(1, Number(body.quantity || 1));
    const unitPrice = Number(body.unitPrice || totalAmount / quantity || 0);
    const customerName = String(body.customerName || 'KSR Customer').trim().slice(0, 120);
    const customerPhone = String(body.customerPhone || '').trim().slice(0, 20);
    const customerEmail = String(body.customerEmail || '').trim().slice(0, 120);

    if (!Number.isFinite(totalAmount) || totalAmount <= 0) {
      return NextResponse.json({ error: 'Invalid order amount' }, { status: 400 });
    }
    if (customerPhone.replace(/[^0-9]/g, '').length < 10) {
      return NextResponse.json({ error: 'Valid 10-digit phone number is required' }, { status: 400 });
    }

    const origin = req.nextUrl.origin;
    const orderId = `${orderRef}_${Date.now().toString().slice(-4)}`;
    const cleanPhone = customerPhone.replace(/[^0-9]/g, '').slice(-10);

    const cfOrder = await createCashfreeOrder({
      orderId,
      amount: totalAmount,
      customerId: `cust_${cleanPhone}`,
      customerName,
      customerPhone: cleanPhone,
      customerEmail: customerEmail || undefined,
      returnUrl: `${origin}/api/public/cashfree/checkout?orderId=${encodeURIComponent(orderId)}&status=return`,
      notifyUrl: `${origin}/api/public/cashfree/webhook`,
      orderNote: `${productName} x${quantity}`,
    });

    if (isMongoConfigured()) {
      await connectToDatabase();
      await PaymentOrder.findOneAndUpdate(
        { orderRef },
        {
          $set: {
            orderRef,
            productSlug,
            productName,
            unitPrice,
            quantity,
            totalAmount,
            upiId: 'cashfree-gateway',
            customerName,
            customerPhone,
            paymentGateway: 'cashfree',
            gatewayOrderId: cfOrder.orderId,
            paymentSessionId: cfOrder.paymentSessionId,
            status: 'pending_verification',
            notes: `Cashfree ${cfOrder.env} order created (${cfOrder.cfOrderId})`,
          },
        },
        { upsert: true, new: true }
      );
      notifyResourceChanged('payments', 'cashfree_created');
    }

    const checkoutUrl = `${origin}/api/public/cashfree/checkout?sessionId=${encodeURIComponent(
      cfOrder.paymentSessionId
    )}&env=${encodeURIComponent(cfOrder.env)}&orderId=${encodeURIComponent(cfOrder.orderId)}`;

    return NextResponse.json({
      configured: true,
      env: cfOrder.env,
      orderRef,
      orderId: cfOrder.orderId,
      paymentSessionId: cfOrder.paymentSessionId,
      checkoutUrl,
    });
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Failed to initialize Cashfree';
    return NextResponse.json({ configured: true, error: message }, { status: 500 });
  }
}
