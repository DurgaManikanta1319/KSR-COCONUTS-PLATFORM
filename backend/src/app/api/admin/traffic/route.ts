import { NextRequest, NextResponse } from 'next/server';
import { requireAdminAndDb } from '@/lib/admin-api';
import { AnalyticsEvent } from '@/models/AnalyticsEvent';
import { Customer } from '@/models/Customer';
import { LoginHistory } from '@/models/LoginHistory';

export async function GET(req: NextRequest) {
  const auth = await requireAdminAndDb();
  if (!auth.ok) return auth.response;

  try {
    const daysParam = Number(req.nextUrl.searchParams.get('days') || '30');
    const days = [1, 7, 30, 90].includes(daysParam) ? daysParam : 30;
    const now = new Date();
    const since = new Date(
      Date.UTC(now.getUTCFullYear(), now.getUTCMonth(), now.getUTCDate() - (days - 1), 0, 0, 0, 0)
    );

    const [trafficAgg, loginAgg, recentLogins, recentCustomers] = await Promise.all([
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
            topPaths: [
              { $group: { _id: { $ifNull: ['$path', '/'] }, count: { $sum: 1 } } },
              { $sort: { count: -1 } },
              { $limit: 8 },
            ],
            dailyTraffic: [
              {
                $group: {
                  _id: { $dateToString: { format: '%Y-%m-%d', date: '$createdAt' } },
                  count: { $sum: 1 },
                },
              },
              { $sort: { _id: 1 } },
            ],
          },
        },
      ]),
      LoginHistory.aggregate([
        { $match: { createdAt: { $gte: since } } },
        {
          $facet: {
            byMethod: [
              { $group: { _id: { $ifNull: ['$authMethod', 'password'] }, count: { $sum: 1 } } },
            ],
            byKind: [
              { $group: { _id: { $ifNull: ['$kind', 'admin'] }, count: { $sum: 1 } } },
            ],
            successVsFail: [
              { $group: { _id: '$success', count: { $sum: 1 } } },
            ],
          },
        },
      ]),
      LoginHistory.find({ createdAt: { $gte: since } })
        .sort({ createdAt: -1 })
        .limit(60)
        .lean(),
      Customer.find()
        .sort({ updatedAt: -1 })
        .limit(20)
        .lean(),
    ]);

    const t = trafficAgg[0] || {};
    const l = loginAgg[0] || {};

    return NextResponse.json({
      days,
      traffic: {
        byType: t.byType || [],
        byDevice: t.byDevice || [],
        uniqueSessions: t.uniqueSessions?.[0]?.count || 0,
        topPaths: t.topPaths || [],
        dailyTraffic: t.dailyTraffic || [],
      },
      logins: {
        byMethod: l.byMethod || [],
        byKind: l.byKind || [],
        successVsFail: l.successVsFail || [],
        recentLogins,
        recentCustomers,
      },
    });
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Failed to load traffic & logins';
    return NextResponse.json({ error: message }, { status: 500 });
  }
}
