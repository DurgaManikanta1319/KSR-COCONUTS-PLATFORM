import { NextRequest, NextResponse } from 'next/server';
import { requireAdminAndDb } from '@/lib/admin-api';
import { Order } from '@/models/Order';
import { PaymentOrder } from '@/models/PaymentOrder';
import { Invoice } from '@/models/Invoice';
import { Customer } from '@/models/Customer';
import { LoginHistory } from '@/models/LoginHistory';
import { AnalyticsEvent } from '@/models/AnalyticsEvent';

export async function GET(req: NextRequest) {
  const auth = await requireAdminAndDb();
  if (!auth.ok) return auth.response;

  try {
    const period = req.nextUrl.searchParams.get('period') || 'monthly';
    const days = period === 'daily' ? 1 : period === 'weekly' ? 7 : 30;
    const now = new Date();
    const since = new Date(
      Date.UTC(now.getUTCFullYear(), now.getUTCMonth(), now.getUTCDate() - (days - 1), 0, 0, 0, 0)
    );

    const [orders, payments, invoices, customerCount, loginCount, trafficCount] =
      await Promise.all([
        Order.find({ createdAt: { $gte: since } }).sort({ createdAt: -1 }).lean(),
        PaymentOrder.find({ createdAt: { $gte: since } }).sort({ createdAt: -1 }).lean(),
        Invoice.find({ createdAt: { $gte: since } }).sort({ createdAt: -1 }).lean(),
        Customer.countDocuments(),
        LoginHistory.countDocuments({ createdAt: { $gte: since }, success: true }),
        AnalyticsEvent.countDocuments({ createdAt: { $gte: since } }),
      ]);

    const orderSummary = {
      total: orders.length,
      completed: orders.filter((o) => o.status === 'completed').length,
      cancelled: orders.filter((o) => o.status === 'cancelled').length,
      refundedAmount: orders.reduce((s, o) => s + Number(o.refundAmount || 0), 0),
      revenue: orders
        .filter((o) => o.status !== 'cancelled')
        .reduce((s, o) => s + Number(o.totalAmount || 0), 0),
    };

    const paymentSummary = {
      verifiedCount: payments.filter((p) => p.status === 'verified').length,
      pendingCount: payments.filter((p) => p.status === 'pending_verification').length,
      rejectedCount: payments.filter((p) => p.status === 'rejected').length,
      verifiedRevenue: payments
        .filter((p) => p.status === 'verified')
        .reduce((s, p) => s + Number(p.totalAmount || 0), 0),
    };

    const productMap = new Map<string, { name: string; qty: number; revenue: number }>();
    for (const o of orders) {
      if (o.status === 'cancelled') continue;
      for (const it of o.items || []) {
        const cur = productMap.get(it.productName) || { name: it.productName, qty: 0, revenue: 0 };
        cur.qty += Number(it.quantity || 0);
        cur.revenue += Number(it.total || 0);
        productMap.set(it.productName, cur);
      }
    }
    for (const p of payments) {
      if (p.status !== 'verified') continue;
      const cur = productMap.get(p.productName) || { name: p.productName, qty: 0, revenue: 0 };
      cur.qty += Number(p.quantity || 0);
      cur.revenue += Number(p.totalAmount || 0);
      productMap.set(p.productName, cur);
    }

    const productPerformance = Array.from(productMap.values()).sort((a, b) => b.revenue - a.revenue);

    return NextResponse.json({
      period,
      days,
      orderSummary,
      paymentSummary,
      invoiceTotal: invoices.reduce((s, i) => s + Number(i.grandTotal || 0), 0),
      invoiceCount: invoices.length,
      customerCount,
      loginCount,
      trafficCount,
      productPerformance,
      orders,
      payments,
    });
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Failed to generate report';
    return NextResponse.json({ error: message }, { status: 500 });
  }
}
