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

    // Align boundary in UTC so daily bucketing matches $dateToString (%Y-%m-%d)
    const now = new Date();
    const since = new Date(
      Date.UTC(now.getUTCFullYear(), now.getUTCMonth(), now.getUTCDate() - (days - 1), 0, 0, 0, 0)
    );

    const [eventAgg, inquiryAgg, paymentAgg, invoiceAgg] = await Promise.all([
      AnalyticsEvent.aggregate([
        { $match: { createdAt: { $gte: since } } },
        {
          $facet: {
            byType: [{ $group: { _id: '$type', count: { $sum: 1 } } }],
            byDevice: [{ $group: { _id: '$device', count: { $sum: 1 } } }],
            uniqueSessions: [
              { $match: { sessionId: { $ne: '' } } },
              { $group: { _id: '$sessionId' } },
              { $count: 'count' },
            ],
            topReferrers: [
              { $match: { type: 'pageview' } },
              {
                $group: {
                  _id: { $ifNull: ['$referrer', 'direct'] },
                  count: { $sum: 1 },
                },
              },
              { $sort: { count: -1 } },
              { $limit: 6 },
            ],
            dailyViews: [
              { $match: { type: 'pageview' } },
              {
                $group: {
                  _id: { $dateToString: { format: '%Y-%m-%d', date: '$createdAt' } },
                  count: { $sum: 1 },
                },
              },
            ],
          },
        },
      ]),

      Inquiry.aggregate([
        { $match: { createdAt: { $gte: since } } },
        {
          $facet: {
            total: [{ $count: 'count' }],
            bySection: [
              { $group: { _id: { $ifNull: ['$section', 'contact'] }, count: { $sum: 1 } } },
            ],
            daily: [
              {
                $group: {
                  _id: { $dateToString: { format: '%Y-%m-%d', date: '$createdAt' } },
                  count: { $sum: 1 },
                },
              },
            ],
          },
        },
      ]),

      PaymentOrder.aggregate([
        { $match: { createdAt: { $gte: since } } },
        {
          $facet: {
            byStatus: [
              {
                $group: {
                  _id: '$status',
                  count: { $sum: 1 },
                  revenue: { $sum: { $ifNull: ['$totalAmount', 0] } },
                },
              },
            ],
            dailyRevenue: [
              { $match: { status: 'verified' } },
              {
                $group: {
                  _id: { $dateToString: { format: '%Y-%m-%d', date: '$createdAt' } },
                  revenue: { $sum: { $ifNull: ['$totalAmount', 0] } },
                },
              },
            ],
            topProducts: [
              {
                $group: {
                  _id: { $ifNull: ['$productName', 'Coconut Product'] },
                  orders: { $sum: 1 },
                  revenue: {
                    $sum: {
                      $cond: [{ $eq: ['$status', 'verified'] }, { $ifNull: ['$totalAmount', 0] }, 0],
                    },
                  },
                },
              },
              { $sort: { orders: -1 } },
              { $limit: 6 },
            ],
          },
        },
      ]),

      Invoice.aggregate([
        { $match: { createdAt: { $gte: since } } },
        { $group: { _id: null, total: { $sum: { $ifNull: ['$grandTotal', 0] } } } },
      ]),
    ]);

    const ev = eventAgg[0] || {};
    const typeMap = new Map<string, number>(
      (ev.byType || []).map((x: { _id: string; count: number }) => [x._id, x.count])
    );
    const pageViews = typeMap.get('pageview') || 0;
    const whatsappClicks = typeMap.get('whatsapp_click') || 0;
    const upiOpens = typeMap.get('upi_open') || 0;
    const uniqueSessions = ev.uniqueSessions?.[0]?.count || 0;

    const deviceCounts = { mobile: 0, desktop: 0, tablet: 0 };
    for (const d of ev.byDevice || []) {
      if (d._id === 'mobile' || d._id === 'tablet' || d._id === 'desktop') {
        deviceCounts[d._id as 'mobile' | 'tablet' | 'desktop'] = d.count;
      }
    }

    const dailyMap = new Map<string, { date: string; views: number; inquiries: number; revenue: number }>();
    for (let i = days - 1; i >= 0; i--) {
      const d = new Date(Date.UTC(now.getUTCFullYear(), now.getUTCMonth(), now.getUTCDate() - i));
      const key = d.toISOString().slice(0, 10);
      dailyMap.set(key, { date: key, views: 0, inquiries: 0, revenue: 0 });
    }

    for (const row of ev.dailyViews || []) {
      const bucket = dailyMap.get(row._id);
      if (bucket) bucket.views = row.count;
    }

    const inq = inquiryAgg[0] || {};
    const totalInquiries = inq.total?.[0]?.count || 0;
    const inquiryBySection: Record<string, number> = {};
    for (const sec of inq.bySection || []) {
      inquiryBySection[sec._id || 'contact'] = sec.count;
    }
    for (const row of inq.daily || []) {
      const bucket = dailyMap.get(row._id);
      if (bucket) bucket.inquiries = row.count;
    }

    const pay = paymentAgg[0] || {};
    let verifiedOrders = 0;
    let pendingOrders = 0;
    let verifiedRevenue = 0;
    for (const st of pay.byStatus || []) {
      if (st._id === 'verified') {
        verifiedOrders = st.count;
        verifiedRevenue = st.revenue;
      } else if (st._id === 'pending_verification') {
        pendingOrders = st.count;
      }
    }
    for (const row of pay.dailyRevenue || []) {
      const bucket = dailyMap.get(row._id);
      if (bucket) bucket.revenue = row.revenue;
    }

    const topReferrers = (ev.topReferrers || []).map((r: { _id: string; count: number }) => ({
      source: r._id || 'direct',
      count: r.count,
    }));

    const topProducts = (pay.topProducts || []).map(
      (p: { _id: string; orders: number; revenue: number }) => ({
        name: p._id,
        orders: p.orders,
        revenue: p.revenue,
      })
    );

    const invoiceTotal = invoiceAgg[0]?.total || 0;

    return NextResponse.json({
      days,
      gaMeasurementId: process.env.NEXT_PUBLIC_GA_MEASUREMENT_ID || '',
      summary: {
        pageViews,
        uniqueVisitors: uniqueSessions || pageViews,
        totalInquiries,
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
