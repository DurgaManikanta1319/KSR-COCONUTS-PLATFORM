'use client';

import React, { useEffect, useState, useCallback } from 'react';
import Link from 'next/link';
import {
  Package,
  Truck,
  MessageSquare,
  Sparkles,
  AlertTriangle,
  CheckCircle2,
  ArrowRight,
  QrCode,
  IndianRupee,
  ShoppingBag,
  Users,
  Activity,
  Download,
  Boxes,
  Sunrise,
  Bell,
  Timer,
} from 'lucide-react';
import { apiFetch } from '@/lib/api-client';

interface Counts {
  products: number;
  delivery: number;
  gallery: number;
  reviews: number;
  faqs: number;
  inquiries: number;
  newInquiries: number;
  pendingPayments: number;
  invoices: number;
  totalCustomers: number;
  pendingOrders: number;
  completedOrders: number;
  lowStockCount: number;
}

interface SalesOverview {
  todayOrders: number;
  todayRevenue: number;
  totalRevenue: number;
}

interface LowStockItem {
  _id: string;
  slug: string;
  title: { en: string };
  stockQty: number;
  lowStockThreshold: number;
}

interface ActivityItem {
  _id: string;
  actorEmail: string;
  action: string;
  resource: string;
  summary: string;
  createdAt: string;
}

interface OverviewResponse {
  mongoConfigured: boolean;
  counts: Counts | null;
  salesOverview: SalesOverview | null;
  lowStockProducts: LowStockItem[];
  recentActivities: ActivityItem[];
}

export default function AdminOverviewPage() {
  const [data, setData] = useState<OverviewResponse | null>(null);
  const [loading, setLoading] = useState<boolean>(true);
  const [error, setError] = useState<string>('');
  const [seeding, setSeeding] = useState(false);
  const [seedMessage, setSeedMessage] = useState('');

  const fetchOverview = useCallback(async (signal?: AbortSignal) => {
    try {
      const res = await apiFetch<OverviewResponse>('/api/admin/overview', { signal });
      setData(res);
      setError('');
    } catch (err) {
      if (err instanceof DOMException && err.name === 'AbortError') return;
      setError(err instanceof Error ? err.message : 'Failed to load dashboard data.');
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    const controller = new AbortController();
    void Promise.resolve().then(() => fetchOverview(controller.signal));

    const onSync = () => void fetchOverview();
    window.addEventListener('ksr:sync', onSync);
    return () => {
      controller.abort();
      window.removeEventListener('ksr:sync', onSync);
    };
  }, [fetchOverview]);

  const handleSeed = async () => {
    setSeeding(true);
    setSeedMessage('');
    setError('');
    try {
      const res = await apiFetch<{ seeded?: Record<string, number> }>('/api/admin/seed', {
        method: 'POST',
      });
      const entries = Object.entries(res.seeded || {});
      if (entries.length === 0) {
        setSeedMessage('All collections already contain data.');
      } else {
        setSeedMessage(`Seeded: ${entries.map(([k, v]) => `${k} (${v})`).join(', ')}`);
      }
      await fetchOverview();
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to seed database.');
    } finally {
      setSeeding(false);
    }
  };

  const mongoConfigured = data?.mongoConfigured ?? true;
  const counts = data?.counts;
  const sales = data?.salesOverview;

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
        <div>
          <h1 className="text-2xl font-bold text-white">Dashboard Overview</h1>
          <p className="text-sm text-neutral-400 mt-1">
            Live business metrics, inventory alerts, and recent operations across KSR Coconuts™.
          </p>
        </div>

        <div className="flex flex-wrap items-center gap-2.5">
          <a
            href="/api/admin/backup"
            className="inline-flex items-center gap-2 px-4 py-2.5 rounded-xl bg-[#0b1911] border border-emerald-500/25 hover:border-emerald-500/50 text-emerald-300 text-sm font-semibold transition-colors"
          >
            <Download className="w-4 h-4" />
            <span>Export Backup</span>
          </a>

          <button
            onClick={handleSeed}
            disabled={seeding || !mongoConfigured}
            className="inline-flex items-center gap-2 px-4 py-2.5 rounded-xl bg-emerald-600 hover:bg-emerald-500 text-white text-sm font-semibold transition-colors cursor-pointer disabled:opacity-50"
          >
            <Sparkles className="w-4 h-4" />
            <span>{seeding ? 'Seeding...' : 'Seed Storefront Data'}</span>
          </button>
        </div>
      </div>

      {!mongoConfigured && (
        <div className="p-4 rounded-2xl bg-amber-500/10 border border-amber-500/30 text-amber-200 flex items-start gap-3">
          <AlertTriangle className="w-5 h-5 text-amber-400 flex-shrink-0 mt-0.5" />
          <div className="text-sm">
            <div className="font-semibold">MongoDB is not configured yet</div>
            <p className="text-amber-200/80 mt-1">
              Add <code className="px-1.5 py-0.5 rounded bg-black/40">MONGODB_URI</code> to{' '}
              <code className="px-1.5 py-0.5 rounded bg-black/40">.env.local</code> to enable live persistence.
            </p>
          </div>
        </div>
      )}

      {error && (
        <div className="p-4 rounded-2xl bg-red-500/10 border border-red-500/30 text-red-300 text-sm">
          {error}
        </div>
      )}

      {seedMessage && (
        <div className="p-4 rounded-2xl bg-emerald-500/10 border border-emerald-500/30 text-emerald-300 text-sm flex items-center gap-2">
          <CheckCircle2 className="w-4 h-4 flex-shrink-0" />
          <span>{seedMessage}</span>
        </div>
      )}

      {/* Live Sales Overview */}
      <div className="grid grid-cols-1 sm:grid-cols-3 gap-4">
        <div className="p-5 rounded-2xl bg-gradient-to-br from-emerald-950/60 to-[#0b1911] border border-emerald-500/25">
          <div className="flex items-center justify-between text-xs font-semibold uppercase tracking-wider text-emerald-300/80">
            <span>Today&apos;s Revenue</span>
            <IndianRupee className="w-4 h-4 text-emerald-400" />
          </div>
          <div className="text-3xl font-extrabold text-white mt-2">
            {loading && !sales ? '—' : `₹${(sales?.todayRevenue || 0).toLocaleString('en-IN')}`}
          </div>
          <div className="text-xs text-neutral-400 mt-1">
            {sales?.todayOrders || 0} orders today
          </div>
        </div>

        <div className="p-5 rounded-2xl bg-[#0b1911] border border-emerald-500/15">
          <div className="flex items-center justify-between text-xs font-semibold uppercase tracking-wider text-neutral-400">
            <span>Total Verified Revenue</span>
            <IndianRupee className="w-4 h-4 text-emerald-400" />
          </div>
          <div className="text-3xl font-extrabold text-white mt-2">
            {loading && !sales ? '—' : `₹${(sales?.totalRevenue || 0).toLocaleString('en-IN')}`}
          </div>
          <Link href="/admin/reports" className="text-xs text-emerald-400 mt-1 inline-block hover:underline">
            View Finance Reports →
          </Link>
        </div>

        <div className="p-5 rounded-2xl bg-[#0b1911] border border-emerald-500/15">
          <div className="flex items-center justify-between text-xs font-semibold uppercase tracking-wider text-neutral-400">
            <span>Orders (Pending / Done)</span>
            <ShoppingBag className="w-4 h-4 text-emerald-400" />
          </div>
          <div className="text-3xl font-extrabold text-white mt-2">
            {counts ? `${counts.pendingOrders} / ${counts.completedOrders}` : '—'}
          </div>
          <Link href="/admin/orders" className="text-xs text-emerald-400 mt-1 inline-block hover:underline">
            Manage Orders →
          </Link>
        </div>
      </div>

      {/* Operational Cards */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4">
        {[
          { label: 'Products', value: counts?.products ?? '—', href: '/admin/products', icon: Package },
          { label: 'Low Stock Alerts', value: counts?.lowStockCount ?? '—', href: '/admin/inventory', icon: Boxes },
          { label: 'Total Customers', value: counts?.totalCustomers ?? '—', href: '/admin/customers', icon: Users },
          { label: 'Pending UPI Orders', value: counts?.pendingPayments ?? '—', href: '/admin/payments', icon: QrCode },
          { label: 'New Enquiries', value: counts ? `${counts.newInquiries} / ${counts.inquiries}` : '—', href: '/admin/inquiries', icon: MessageSquare },
          { label: 'Delivery Zones', value: counts?.delivery ?? '—', href: '/admin/delivery', icon: Truck },
        ].map((card) => {
          const Icon = card.icon;
          return (
            <Link
              key={card.label}
              href={card.href}
              className="p-5 rounded-2xl bg-[#0b1911] border border-emerald-500/15 hover:border-emerald-500/40 transition-colors group"
            >
              <div className="flex items-center justify-between">
                <span className="text-xs font-semibold uppercase tracking-wider text-neutral-400">
                  {card.label}
                </span>
                <Icon className="w-4 h-4 text-emerald-400" />
              </div>
              <div className="text-3xl font-bold text-white mt-3">
                {loading && !counts ? (
                  <span className="inline-block w-14 h-8 rounded-lg bg-white/5 animate-pulse" />
                ) : (
                  card.value
                )}
              </div>
              <div className="mt-3 text-xs text-emerald-400 flex items-center gap-1 group-hover:gap-2 transition-all">
                <span>Manage</span>
                <ArrowRight className="w-3.5 h-3.5" />
              </div>
            </Link>
          );
        })}
      </div>

      {/* App Controls & Scheduled Banners */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-4">
        <Link
          href="/admin/maintenance#scheduled-banners"
          className="p-5 rounded-2xl bg-[#0b1911] border border-amber-500/20 hover:border-amber-400/50 transition-colors flex items-center justify-between gap-3 group"
        >
          <div className="flex items-center gap-3">
            <div className="w-10 h-10 rounded-xl bg-amber-500/15 text-amber-400 flex items-center justify-center shrink-0">
              <Sunrise className="w-5 h-5" />
            </div>
            <div>
              <div className="text-sm font-bold text-white">Morning &amp; Night Banners</div>
              <div className="text-xs text-neutral-400">Custom fresh startup &amp; sleep timings</div>
            </div>
          </div>
          <ArrowRight className="w-4 h-4 text-amber-400 group-hover:translate-x-1 transition-transform" />
        </Link>

        <Link
          href="/admin/notifications"
          className="p-5 rounded-2xl bg-[#0b1911] border border-emerald-500/20 hover:border-emerald-400/50 transition-colors flex items-center justify-between gap-3 group"
        >
          <div className="flex items-center gap-3">
            <div className="w-10 h-10 rounded-xl bg-emerald-500/15 text-emerald-400 flex items-center justify-center shrink-0">
              <Bell className="w-5 h-5" />
            </div>
            <div>
              <div className="text-sm font-bold text-white">Notifications &amp; Alerts</div>
              <div className="text-xs text-neutral-400">Instant Android push notifications</div>
            </div>
          </div>
          <ArrowRight className="w-4 h-4 text-emerald-400 group-hover:translate-x-1 transition-transform" />
        </Link>

        <Link
          href="/admin/festivals"
          className="p-5 rounded-2xl bg-[#0b1911] border border-emerald-500/20 hover:border-emerald-400/50 transition-colors flex items-center justify-between gap-3 group"
        >
          <div className="flex items-center gap-3">
            <div className="w-10 h-10 rounded-xl bg-emerald-500/15 text-emerald-400 flex items-center justify-center shrink-0">
              <Sparkles className="w-5 h-5" />
            </div>
            <div>
              <div className="text-sm font-bold text-white">Festivals &amp; Banners</div>
              <div className="text-xs text-neutral-400">Seasonal app popup banners</div>
            </div>
          </div>
          <ArrowRight className="w-4 h-4 text-emerald-400 group-hover:translate-x-1 transition-transform" />
        </Link>

        <Link
          href="/admin/maintenance#launch-countdown"
          className="p-5 rounded-2xl bg-[#0b1911] border border-emerald-500/20 hover:border-emerald-400/50 transition-colors flex items-center justify-between gap-3 group"
        >
          <div className="flex items-center gap-3">
            <div className="w-10 h-10 rounded-xl bg-emerald-500/15 text-emerald-400 flex items-center justify-center shrink-0">
              <Timer className="w-5 h-5" />
            </div>
            <div>
              <div className="text-sm font-bold text-white">Play Store Countdown</div>
              <div className="text-xs text-neutral-400">Dec 31 – Jan 1 launch popup</div>
            </div>
          </div>
          <ArrowRight className="w-4 h-4 text-emerald-400 group-hover:translate-x-1 transition-transform" />
        </Link>
      </div>

      {/* Low Stock Alerts & Recent Activity */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        <div className="p-5 rounded-2xl bg-[#0b1911] border border-emerald-500/15 space-y-3">
          <div className="flex items-center justify-between">
            <h2 className="text-sm font-bold text-white flex items-center gap-2">
              <AlertTriangle className="w-4 h-4 text-amber-400" />
              Low-Stock Alerts
            </h2>
            <Link href="/admin/inventory" className="text-xs text-emerald-400 hover:underline">
              Restock →
            </Link>
          </div>
          {!data?.lowStockProducts?.length ? (
            <p className="text-xs text-neutral-400 py-4">All products are sufficiently stocked.</p>
          ) : (
            <div className="space-y-2">
              {data.lowStockProducts.map((p) => (
                <div
                  key={p._id}
                  className="flex items-center justify-between p-3 rounded-xl bg-amber-500/5 border border-amber-500/20 text-xs"
                >
                  <span className="font-semibold text-white">{p.title?.en || p.slug}</span>
                  <span className="text-amber-300 font-bold">
                    {p.stockQty} left (min {p.lowStockThreshold})
                  </span>
                </div>
              ))}
            </div>
          )}
        </div>

        <div className="p-5 rounded-2xl bg-[#0b1911] border border-emerald-500/15 space-y-3">
          <div className="flex items-center justify-between">
            <h2 className="text-sm font-bold text-white flex items-center gap-2">
              <Activity className="w-4 h-4 text-emerald-400" />
              Recent Admin Activities
            </h2>
            <Link href="/admin/security" className="text-xs text-emerald-400 hover:underline">
              Full Audit Log →
            </Link>
          </div>
          {!data?.recentActivities?.length ? (
            <p className="text-xs text-neutral-400 py-4">No recent activity recorded yet.</p>
          ) : (
            <div className="space-y-2">
              {data.recentActivities.map((act) => (
                <div
                  key={act._id}
                  className="flex items-center justify-between gap-3 p-2.5 rounded-xl bg-black/25 border border-white/5 text-xs"
                >
                  <div className="min-w-0">
                    <div className="text-neutral-200 truncate">{act.summary}</div>
                    <div className="text-[11px] text-neutral-500">{act.actorEmail}</div>
                  </div>
                  <span className="text-[10px] text-neutral-500 whitespace-nowrap">
                    {new Date(act.createdAt).toLocaleTimeString()}
                  </span>
                </div>
              ))}
            </div>
          )}
        </div>
      </div>
    </div>
  );
}
