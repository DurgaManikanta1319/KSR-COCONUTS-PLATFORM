import os from 'node:os';
import { NextResponse } from 'next/server';
import mongoose from 'mongoose';
import { requireAdminAndDb } from '@/lib/admin-api';
import { getSyncVersion } from '@/lib/site-sync';
import { AnalyticsEvent } from '@/models/AnalyticsEvent';
import { Customer } from '@/models/Customer';
import { Inquiry } from '@/models/Inquiry';
import { LoginHistory } from '@/models/LoginHistory';
import { Order } from '@/models/Order';
import { PaymentOrder } from '@/models/PaymentOrder';
import { Product } from '@/models/Product';
import { SiteSettings } from '@/models/SiteSettings';

export async function GET() {
  const auth = await requireAdminAndDb();
  if (!auth.ok) return auth.response;

  try {
    const startMs = Date.now();
    const db = mongoose.connection.db;

    let pingMs = 0;
    let dbStats: Record<string, unknown> = {};
    if (db) {
      const pingStart = Date.now();
      await db.admin().ping();
      pingMs = Date.now() - pingStart;
      try {
        dbStats = (await db.stats()) as Record<string, unknown>;
      } catch {
        dbStats = {};
      }
    }

    const now = new Date();
    const last15m = new Date(now.getTime() - 15 * 60 * 1000);
    const last24h = new Date(now.getTime() - 24 * 60 * 60 * 1000);

    const [
      customersCount,
      ordersCount,
      paymentsCount,
      productsCount,
      inquiriesCount,
      events24h,
      activeSessions15m,
      logins24h,
      failedLogins,
      appErrors,
      rejectedPayments,
      cancelledOrders,
      lowStockProducts,
      pendingPayments,
      newInquiries,
      settings,
    ] = await Promise.all([
      Customer.countDocuments(),
      Order.countDocuments(),
      PaymentOrder.countDocuments(),
      Product.countDocuments(),
      Inquiry.countDocuments(),
      AnalyticsEvent.countDocuments({ createdAt: { $gte: last24h } }),
      AnalyticsEvent.distinct('sessionId', {
        createdAt: { $gte: last15m },
        sessionId: { $ne: '' },
      }),
      LoginHistory.countDocuments({ createdAt: { $gte: last24h }, success: true }),
      LoginHistory.find({ success: false }).sort({ createdAt: -1 }).limit(20).lean(),
      AnalyticsEvent.find({ type: 'app_error' }).sort({ createdAt: -1 }).limit(20).lean(),
      PaymentOrder.find({ status: 'rejected' })
        .select('orderRef customerName totalAmount createdAt')
        .sort({ createdAt: -1 })
        .limit(10)
        .lean(),
      Order.find({ status: 'cancelled' })
        .select('orderNumber customerName totalAmount createdAt')
        .sort({ createdAt: -1 })
        .limit(10)
        .lean(),
      Product.find({ $expr: { $lte: ['$stockQty', '$lowStockThreshold'] } })
        .select('slug title stockQty lowStockThreshold')
        .limit(10)
        .lean(),
      PaymentOrder.countDocuments({ status: 'pending_verification' }),
      Inquiry.countDocuments({ status: 'new' }),
      SiteSettings.findOne({ key: 'default' }).select('maintenanceBanner').lean(),
    ]);

    const queryLatencyMs = Date.now() - startMs;
    const mem = process.memoryUsage();
    const totalMem = os.totalmem();
    const freeMem = os.freemem();

    const alerts: {
      id: string;
      severity: 'critical' | 'warning' | 'info';
      title: string;
      detail: string;
      timestamp: string;
    }[] = [];

    if (settings?.maintenanceBanner?.enabled) {
      alerts.push({
        id: 'maintenance-on',
        severity: 'warning',
        title: 'Maintenance Mode Enabled',
        detail: settings.maintenanceBanner.messageEn || 'Public storefront is in maintenance mode.',
        timestamp: now.toISOString(),
      });
    }
    if (pendingPayments > 0) {
      alerts.push({
        id: 'pending-upi',
        severity: 'warning',
        title: `${pendingPayments} Pending UPI Payment(s)`,
        detail: 'Verify UTR numbers in UPI Payments to confirm customer orders.',
        timestamp: now.toISOString(),
      });
    }
    if (newInquiries > 0) {
      alerts.push({
        id: 'new-inquiries',
        severity: 'info',
        title: `${newInquiries} New Customer Enquir${newInquiries === 1 ? 'y' : 'ies'}`,
        detail: 'Open Enquiries & Support to respond.',
        timestamp: now.toISOString(),
      });
    }
    if (failedLogins.length > 0) {
      alerts.push({
        id: 'failed-logins',
        severity: failedLogins.length >= 5 ? 'critical' : 'warning',
        title: `${failedLogins.length} Failed Login Attempt(s)`,
        detail: `Latest: ${failedLogins[0]?.email || 'unknown'} (${failedLogins[0]?.reason || 'denied'})`,
        timestamp: String(failedLogins[0]?.createdAt || now.toISOString()),
      });
    }
    for (const p of lowStockProducts) {
      alerts.push({
        id: `low-stock-${p.slug}`,
        severity: (p.stockQty ?? 0) <= 5 ? 'critical' : 'warning',
        title: `Low Stock: ${p.title?.en || p.slug}`,
        detail: `Remaining: ${p.stockQty ?? 0} (threshold ${p.lowStockThreshold ?? 20})`,
        timestamp: now.toISOString(),
      });
    }

    return NextResponse.json({
      timestamp: now.toISOString(),
      syncVersion: getSyncVersion(),
      overview: {
        status: 'healthy',
        uptimeSeconds: Math.floor(process.uptime()),
        pingMs,
        queryLatencyMs,
        events24h,
        activeSessions15m: activeSessions15m.length,
        logins24h,
        errorsCount: failedLogins.length + appErrors.length,
        alertsCount: alerts.length,
      },
      errors: {
        failedLogins,
        appErrors,
        rejectedPayments,
        cancelledOrders,
      },
      performance: {
        pingMs,
        queryLatencyMs,
        heapUsedMb: Number((mem.heapUsed / 1024 / 1024).toFixed(1)),
        heapTotalMb: Number((mem.heapTotal / 1024 / 1024).toFixed(1)),
        rssMb: Number((mem.rss / 1024 / 1024).toFixed(1)),
        externalMb: Number((mem.external / 1024 / 1024).toFixed(1)),
      },
      server: {
        hostname: os.hostname(),
        platform: os.platform(),
        arch: os.arch(),
        nodeVersion: process.version,
        cpuCount: os.cpus().length,
        cpuModel: os.cpus()[0]?.model || 'Unknown',
        loadAvg: os.loadavg().map((n) => Number(n.toFixed(2))),
        totalMemMb: Math.round(totalMem / 1024 / 1024),
        freeMemMb: Math.round(freeMem / 1024 / 1024),
        uptimeSeconds: Math.floor(process.uptime()),
      },
      database: {
        connected: mongoose.connection.readyState === 1,
        name: db?.databaseName || 'ksr_coconuts',
        pingMs,
        collections: Number(dbStats.collections || 0),
        objects: Number(dbStats.objects || 0),
        dataSizeMb: Number((Number(dbStats.dataSize || 0) / 1024 / 1024).toFixed(2)),
        storageSizeMb: Number((Number(dbStats.storageSize || 0) / 1024 / 1024).toFixed(2)),
        counts: {
          customers: customersCount,
          orders: ordersCount,
          payments: paymentsCount,
          products: productsCount,
          inquiries: inquiriesCount,
        },
      },
      uptime: {
        serverUptimeSeconds: Math.floor(process.uptime()),
        osUptimeSeconds: Math.floor(os.uptime()),
        dbConnected: mongoose.connection.readyState === 1,
        sseSyncVersion: getSyncVersion(),
      },
      alerts,
    });
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Failed to load monitoring data';
    return NextResponse.json({ error: message }, { status: 500 });
  }
}
