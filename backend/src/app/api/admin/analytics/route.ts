import { NextRequest, NextResponse } from 'next/server';
import { requireAdminAndDb } from '@/lib/admin-api';
import { AnalyticsEvent } from '@/models/AnalyticsEvent';
import { Inquiry } from '@/models/Inquiry';
import { PaymentOrder } from '@/models/PaymentOrder';
import { Invoice } from '@/models/Invoice';

export async function GET(req: NextRequest) {
  const auth = await requireAdminAndDb();
  if (!auth.ok) return auth.response;

  try {
    const daysParam = Number(req.nextUrl.searchParams.get('days') || '30');
    const days = [7, 30, 90].includes(daysParam) ? daysParam : 30;
    const since = new Date();
    since.setDate(since.getDate() - days);
    since.setHours(0, 0, 0, 0);

    const [events, inquiries, payments, invoices] = await Promise.all([
      AnalyticsEvent.find({ createdAt: { $gte: since } }).lean(),
      Inquiry.find({ createdAt: { $gte: since } }).lean(),
      PaymentOrder.find({ createdAt: { $gte: since } }).lean(),
      Invoice.find({ createdAt: { $gte: since } }).lean(),
    ]);

    const pageViews = events.filter((e) => e.type === 'pageview').length;
    const uniqueSessions = new Set(
      events.map((e) => e.sessionId).filter((s) => Boolean(s))
    ).size;

    const whatsappClicks = events.filter((e) => e.type === 'whatsapp_click').length;
    const upiOpens = events.filter((e) => e.type === 'upi_open').length;

    const deviceCounts = { mobile: 0, desktop: 0, tablet: 0 };
    const referrerMap = new Map<string, number>();
    const dailyMap = new Map<string, { date: string; views: number; inquiries: number; revenue: number }>();

    for (let i = days - 1; i >= 0; i--) {
      const d = new Date();
      d.setDate(d.getDate() - i);
      const key = d.toISOString().slice(0, 10);
      dailyMap.set(key, { date: key, views: 0, inquiries: 0, revenue: 0 });
    }

    for (const ev of events) {
      if (ev.device === 'mobile' || ev.device === 'tablet' || ev.device === 'desktop') {
        deviceCounts[ev.device] += 1;
      }
      if (ev.type === 'pageview') {
        const ref = ev.referrer || 'direct';
        referrerMap.set(ref, (referrerMap.get(ref) || 0) + 1);
        if (ev.createdAt) {
          const dayKey = new Date(ev.createdAt).toISOString().slice(0, 10);
          const bucket = dailyMap.get(dayKey);
          if (bucket) bucket.views += 1;
        }
      }
    }

    const inquiryBySection: Record<string, number> = {};
    for (const inq of inquiries) {
      const sec = inq.section || 'contact';
      inquiryBySection[sec] = (inquiryBySection[sec] || 0) + 1;
      const inqCreatedAt = (inq as { createdAt?: Date | string }).createdAt;
      if (inqCreatedAt) {
        const dayKey = new Date(inqCreatedAt).toISOString().slice(0, 10);
        const bucket = dailyMap.get(dayKey);
        if (bucket) bucket.inquiries += 1;
      }
    }

    let verifiedRevenue = 0;
    let verifiedOrders = 0;
    let pendingOrders = 0;
    const productDemand = new Map<string, { name: string; orders: number; revenue: number }>();

    for (const pay of payments) {
      if (pay.status === 'verified') {
        verifiedRevenue += Number(pay.totalAmount || 0);
        verifiedOrders += 1;
        const payCreatedAt = (pay as { createdAt?: Date | string }).createdAt;
        if (payCreatedAt) {
          const dayKey = new Date(payCreatedAt).toISOString().slice(0, 10);
          const bucket = dailyMap.get(dayKey);
          if (bucket) bucket.revenue += Number(pay.totalAmount || 0);
        }
      } else if (pay.status === 'pending_verification') {
        pendingOrders += 1;
      }

      const pName = pay.productName || 'Coconut Product';
      const current = productDemand.get(pName) || { name: pName, orders: 0, revenue: 0 };
      current.orders += 1;
      if (pay.status === 'verified') {
        current.revenue += Number(pay.totalAmount || 0);
      }
      productDemand.set(pName, current);
    }

    const invoiceTotal = invoices.reduce((sum, inv) => sum + Number(inv.grandTotal || 0), 0);

    const topReferrers = Array.from(referrerMap.entries())
      .map(([source, count]) => ({ source, count }))
      .sort((a, b) => b.count - a.count)
      .slice(0, 6);

    const topProducts = Array.from(productDemand.values())
      .sort((a, b) => b.orders - a.orders)
      .slice(0, 6);

    return NextResponse.json({
      days,
      gaMeasurementId: process.env.NEXT_PUBLIC_GA_MEASUREMENT_ID || '',
      summary: {
        pageViews,
        uniqueVisitors: uniqueSessions || pageViews,
        totalInquiries: inquiries.length,
        verifiedOrders,
        pendingOrders,
        verifiedRevenue,
        invoiceTotal,
        whatsappClicks,
        upiOpens,
      },
      devices: deviceCounts,
      inquiryBySection,
      topReferrers,
      topProducts,
      daily: Array.from(dailyMap.values()),
    });
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Failed to load analytics';
    return NextResponse.json({ error: message }, { status: 500 });
  }
}
