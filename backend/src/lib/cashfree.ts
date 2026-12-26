import crypto from 'crypto';

export type CashfreeEnv = 'SANDBOX' | 'PRODUCTION';

export interface CashfreeConfig {
  appId: string;
  secretKey: string;
  env: CashfreeEnv;
  baseUrl: string;
}

export function getCashfreeConfig(): CashfreeConfig | null {
  const appId = process.env.CASHFREE_APP_ID?.trim() || '';
  const secretKey = process.env.CASHFREE_SECRET_KEY?.trim() || '';
  if (!appId || !secretKey) return null;

  const rawEnv = (process.env.CASHFREE_ENV || 'SANDBOX').trim().toUpperCase();
  const env: CashfreeEnv = rawEnv === 'PRODUCTION' ? 'PRODUCTION' : 'SANDBOX';
  const baseUrl =
    env === 'PRODUCTION'
      ? 'https://api.cashfree.com/pg'
      : 'https://sandbox.cashfree.com/pg';

  return { appId, secretKey, env, baseUrl };
}

export async function createCashfreeOrder(input: {
  orderId: string;
  amount: number;
  customerId: string;
  customerName: string;
  customerPhone: string;
  customerEmail?: string;
  returnUrl: string;
  notifyUrl?: string;
  orderNote?: string;
}) {
  const cfg = getCashfreeConfig();
  if (!cfg) {
    throw new Error('Cashfree credentials are not configured on the server.');
  }

  const cleanPhone = input.customerPhone.replace(/[^0-9]/g, '').slice(-10) || '9999999999';
  const res = await fetch(`${cfg.baseUrl}/orders`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'x-api-version': '2023-08-01',
      'x-client-id': cfg.appId,
      'x-client-secret': cfg.secretKey,
    },
    body: JSON.stringify({
      order_id: input.orderId,
      order_amount: Number(input.amount.toFixed(2)),
      order_currency: 'INR',
      customer_details: {
        customer_id: input.customerId,
        customer_name: input.customerName || 'KSR Customer',
        customer_phone: cleanPhone,
        ...(input.customerEmail ? { customer_email: input.customerEmail } : {}),
      },
      order_meta: {
        return_url: input.returnUrl,
        ...(input.notifyUrl ? { notify_url: input.notifyUrl } : {}),
      },
      ...(input.orderNote ? { order_note: input.orderNote } : {}),
    }),
  });

  const data = (await res.json().catch(() => ({}))) as Record<string, unknown>;
  if (!res.ok) {
    throw new Error(String(data.message || 'Cashfree order creation failed'));
  }

  return {
    env: cfg.env,
    orderId: String(data.order_id || input.orderId),
    cfOrderId: String(data.cf_order_id || ''),
    paymentSessionId: String(data.payment_session_id || ''),
    orderStatus: String(data.order_status || 'ACTIVE'),
  };
}

export async function fetchCashfreeOrder(orderId: string) {
  const cfg = getCashfreeConfig();
  if (!cfg) {
    throw new Error('Cashfree credentials are not configured on the server.');
  }

  const res = await fetch(`${cfg.baseUrl}/orders/${encodeURIComponent(orderId)}`, {
    method: 'GET',
    headers: {
      'x-api-version': '2023-08-01',
      'x-client-id': cfg.appId,
      'x-client-secret': cfg.secretKey,
    },
  });

  const data = (await res.json().catch(() => ({}))) as Record<string, unknown>;
  if (!res.ok) {
    throw new Error(String(data.message || 'Cashfree order verification failed'));
  }

  return {
    env: cfg.env,
    orderId: String(data.order_id || orderId),
    orderStatus: String(data.order_status || ''),
    orderAmount: Number(data.order_amount || 0),
    cfOrderId: String(data.cf_order_id || ''),
  };
}

export function verifyCashfreeWebhookSignature(
  rawBody: string,
  timestamp: string,
  signature: string
): boolean {
  const cfg = getCashfreeConfig();
  if (!cfg || !timestamp || !signature) return false;
  const payload = `${timestamp}${rawBody}`;
  const expected = crypto
    .createHmac('sha256', cfg.secretKey)
    .update(payload)
    .digest('base64');
  return expected === signature;
}
