'use client';

import React, { useEffect, useState, useCallback } from 'react';
import {
  BarChart3,
  Eye,
  Users,
  MessageSquare,
  IndianRupee,
  RefreshCw,
  ExternalLink,
  Smartphone,
  Monitor,
  Tablet,
  Globe,
  TrendingUp,
  CheckCircle2,
  AlertCircle,
  Package,
} from 'lucide-react';

interface AnalyticsPayload {
  days: number;
  gaMeasurementId: string;
  summary: {
    pageViews: number;
    uniqueVisitors: number;
    totalInquiries: number;
    verifiedOrders: number;
    pendingOrders: number;
    verifiedRevenue: number;
    invoiceTotal: number;
    whatsappClicks: number;
    upiOpens: number;
  };
  devices: {
    mobile: number;
    desktop: number;
    tablet: number;
  };
  inquiryBySection: Record<string, number>;
  topReferrers: { source: string; count: number }[];
  topProducts: { name: string; orders: number; revenue: number }[];
  daily: { date: string; views: number; inquiries: number; revenue: number }[];
}

export default function AdminAnalyticsPage() {
  const [days, setDays] = useState<7 | 30 | 90>(30);
  const [data, setData] = useState<AnalyticsPayload | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  const loadAnalytics = useCallback(async (selectedDays: number, signal?: AbortSignal) => {
    try {
      const res = await fetch(`/api/admin/analytics?days=${selectedDays}`, {
        cache: 'no-store',
        signal,
      });
      const json = await res.json();
      if (!res.ok) {
        setError(json.error || 'Failed to load analytics');
        return;
      }
      setData(json);
      setError('');
    } catch (err) {
      if (err instanceof DOMException && err.name === 'AbortError') return;
      setError('Failed to connect to analytics API.');
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    const controller = new AbortController();
    void Promise.resolve().then(() => loadAnalytics(days, controller.signal));
    return () => controller.abort();
  }, [days, loadAnalytics]);

  const gaId =
    process.env.NEXT_PUBLIC_GA_MEASUREMENT_ID || data?.gaMeasurementId || '';

  const totalDevices = data
    ? data.devices.mobile + data.devices.desktop + data.devices.tablet
    : 0;

  const recentDays = data ? data.daily.slice(-14) : [];
  const maxViews = Math.max(1, ...recentDays.map((d) => d.views));

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl font-extrabold text-white flex items-center gap-2.5">
            <BarChart3 className="w-6 h-6 text-emerald-400" />
            Google Analytics &amp; Insights
          </h1>
          <p className="text-sm text-neutral-400 mt-1">
            Live storefront traffic, device breakdown, enquiries, and UPI revenue metrics.
          </p>
        </div>

        <div className="flex items-center gap-2">
          {([7, 30, 90] as const).map((d) => (
            <button
              key={d}
              onClick={() => setDays(d)}
              className={`px-3 py-1.5 rounded-lg text-xs font-semibold transition-colors cursor-pointer ${
                days === d
                  ? 'bg-emerald-500/20 text-emerald-300 border border-emerald-500/40'
                  : 'bg-[#0b1911] text-neutral-400 border border-white/10 hover:text-white'
              }`}
            >
              {d}D
            </button>
          ))}
          <button
            onClick={() => loadAnalytics(days)}
            disabled={loading}
            className="p-2 rounded-lg bg-[#0b1911] border border-white/10 text-neutral-300 hover:text-white cursor-pointer disabled:opacity-50"
            title="Refresh analytics"
          >
            <RefreshCw className={`w-4 h-4 ${loading ? 'animate-spin' : ''}`} />
          </button>
        </div>
      </div>

      {/* Google Analytics 4 Connection Banner */}
      <div className="rounded-2xl bg-[#0b1911] border border-emerald-500/20 p-4 sm:p-5 flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div className="flex items-start gap-3">
          {gaId ? (
            <CheckCircle2 className="w-5 h-5 text-emerald-400 mt-0.5 flex-shrink-0" />
          ) : (
            <AlertCircle className="w-5 h-5 text-amber-400 mt-0.5 flex-shrink-0" />
          )}
          <div>
            <div className="text-sm font-bold text-white flex items-center gap-2">
              Google Analytics 4 (GA4)
              <span
                className={`text-[11px] px-2 py-0.5 rounded-full font-medium ${
                  gaId
                    ? 'bg-emerald-500/15 text-emerald-300 border border-emerald-500/30'
                    : 'bg-amber-500/15 text-amber-300 border border-amber-500/30'
                }`}
              >
                {gaId ? `Connected (${gaId})` : 'Not Configured'}
              </span>
            </div>
            <p className="text-xs text-neutral-400 mt-1">
              {gaId
                ? 'GA4 gtag.js is active on the storefront alongside built-in first-party MongoDB analytics.'
                : 'Set NEXT_PUBLIC_GA_MEASUREMENT_ID=G-XXXXXXXXXX in frontend/.env.local to enable Google Analytics 4 tracking. Built-in first-party analytics below are already active.'}
            </p>
          </div>
        </div>

        <a
          href="https://analytics.google.com/"
          target="_blank"
          rel="noopener noreferrer"
          className="inline-flex items-center gap-2 px-3.5 py-2 rounded-xl text-xs font-semibold bg-emerald-500/15 text-emerald-300 border border-emerald-500/30 hover:bg-emerald-500/25 transition-colors self-start sm:self-center"
        >
          <span>Open GA4 Console</span>
          <ExternalLink className="w-3.5 h-3.5" />
        </a>
      </div>

      {error && (
        <div className="rounded-xl bg-red-500/10 border border-red-500/30 px-4 py-3 text-sm text-red-300">
          {error}
        </div>
      )}

      {/* KPI Cards */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
        <KpiCard
          title="Page Views"
          value={data ? data.summary.pageViews.toLocaleString() : '—'}
          subtitle={`Last ${days} days`}
          icon={Eye}
        />
        <KpiCard
          title="Unique Visitors"
          value={data ? data.summary.uniqueVisitors.toLocaleString() : '—'}
          subtitle="Distinct sessions"
          icon={Users}
        />
        <KpiCard
          title="Customer Enquiries"
          value={data ? data.summary.totalInquiries.toLocaleString() : '—'}
          subtitle={`WhatsApp & form leads`}
          icon={MessageSquare}
        />
        <KpiCard
          title="Verified UPI Revenue"
          value={
            data
              ? `₹${data.summary.verifiedRevenue.toLocaleString('en-IN')}`
              : '—'
          }
          subtitle={
            data
              ? `${data.summary.verifiedOrders} paid • ${data.summary.pendingOrders} pending`
              : ''
          }
          icon={IndianRupee}
        />
      </div>

      {/* Traffic Trend + Device Breakdown */}
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        {/* 14-Day Traffic Chart */}
        <div className="lg:col-span-2 rounded-2xl bg-[#0b1911] border border-emerald-500/15 p-5">
          <div className="flex items-center justify-between mb-4">
            <div>
              <h2 className="text-sm font-bold text-white flex items-center gap-2">
                <TrendingUp className="w-4 h-4 text-emerald-400" />
                Daily Storefront Page Views (Last 14 Days)
              </h2>
              <p className="text-xs text-neutral-400 mt-0.5">
                Hover bars to inspect daily views &amp; enquiries
              </p>
            </div>
          </div>

          <div className="h-44 flex items-end gap-1.5 pt-4">
            {recentDays.map((day) => {
              const heightPct = Math.max(6, Math.round((day.views / maxViews) * 100));
              return (
                <div
                  key={day.date}
                  className="flex-1 flex flex-col items-center gap-1.5 group"
                  title={`${day.date}: ${day.views} views, ${day.inquiries} enquiries`}
                >
                  <div className="w-full flex items-end justify-center h-32">
                    <div
                      style={{ height: `${heightPct}%` }}
                      className="w-full max-w-[26px] rounded-t-md bg-emerald-500/40 group-hover:bg-emerald-400/70 border border-emerald-400/30 transition-all"
                    />
                  </div>
                  <span className="text-[10px] text-neutral-500">
                    {day.date.slice(5)}
                  </span>
                </div>
              );
            })}
          </div>
        </div>

        {/* Device Breakdown */}
        <div className="rounded-2xl bg-[#0b1911] border border-emerald-500/15 p-5 space-y-4">
          <h2 className="text-sm font-bold text-white">Device Breakdown</h2>
          <div className="space-y-3">
            <DeviceRow
              label="Mobile"
              count={data?.devices.mobile || 0}
              total={totalDevices}
              icon={Smartphone}
            />
            <DeviceRow
              label="Desktop"
              count={data?.devices.desktop || 0}
              total={totalDevices}
              icon={Monitor}
            />
            <DeviceRow
              label="Tablet"
              count={data?.devices.tablet || 0}
              total={totalDevices}
              icon={Tablet}
            />
          </div>

          <div className="pt-3 border-t border-white/10 text-xs text-neutral-400 flex justify-between">
            <span>Invoiced Total ({days}D)</span>
            <span className="text-white font-semibold">
              ₹{(data?.summary.invoiceTotal || 0).toLocaleString('en-IN')}
            </span>
          </div>
        </div>
      </div>

      {/* Referrers, Top Products, Inquiry Sources */}
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        {/* Top Referrers */}
        <div className="rounded-2xl bg-[#0b1911] border border-emerald-500/15 p-5">
          <h2 className="text-sm font-bold text-white flex items-center gap-2 mb-4">
            <Globe className="w-4 h-4 text-emerald-400" />
            Top Traffic Sources
          </h2>
          {data && data.topReferrers.length > 0 ? (
            <ul className="space-y-2.5">
              {data.topReferrers.map((r) => (
                <li
                  key={r.source}
                  className="flex items-center justify-between text-xs py-1.5 border-b border-white/5 last:border-0"
                >
                  <span className="text-neutral-300 truncate">{r.source}</span>
                  <span className="text-emerald-300 font-semibold">{r.count}</span>
                </li>
              ))}
            </ul>
          ) : (
            <p className="text-xs text-neutral-500">No traffic recorded in this period yet.</p>
          )}
        </div>

        {/* Top Products */}
        <div className="rounded-2xl bg-[#0b1911] border border-emerald-500/15 p-5">
          <h2 className="text-sm font-bold text-white flex items-center gap-2 mb-4">
            <Package className="w-4 h-4 text-emerald-400" />
            Top Products (Orders)
          </h2>
          {data && data.topProducts.length > 0 ? (
            <ul className="space-y-2.5">
              {data.topProducts.map((p) => (
                <li
                  key={p.name}
                  className="flex items-center justify-between text-xs py-1.5 border-b border-white/5 last:border-0"
                >
                  <span className="text-neutral-300 truncate">{p.name}</span>
                  <span className="text-emerald-300 font-semibold">
                    {p.orders} orders (₹{p.revenue.toLocaleString('en-IN')})
                  </span>
                </li>
              ))}
            </ul>
          ) : (
            <p className="text-xs text-neutral-500">No product orders recorded in this period.</p>
          )}
        </div>

        {/* Enquiries by Section */}
        <div className="rounded-2xl bg-[#0b1911] border border-emerald-500/15 p-5">
          <h2 className="text-sm font-bold text-white flex items-center gap-2 mb-4">
            <MessageSquare className="w-4 h-4 text-emerald-400" />
            Enquiries by Section
          </h2>
          {data && Object.keys(data.inquiryBySection).length > 0 ? (
            <ul className="space-y-2.5">
              {Object.entries(data.inquiryBySection).map(([section, count]) => (
                <li
                  key={section}
                  className="flex items-center justify-between text-xs py-1.5 border-b border-white/5 last:border-0"
                >
                  <span className="text-neutral-300 capitalize">{section}</span>
                  <span className="text-emerald-300 font-semibold">{count}</span>
                </li>
              ))}
            </ul>
          ) : (
            <p className="text-xs text-neutral-500">No enquiries recorded in this period.</p>
          )}
        </div>
      </div>
    </div>
  );
}

function KpiCard({
  title,
  value,
  subtitle,
  icon: Icon,
}: {
  title: string;
  value: string;
  subtitle: string;
  icon: React.ComponentType<{ className?: string }>;
}) {
  return (
    <div className="rounded-2xl bg-[#0b1911] border border-emerald-500/15 p-5">
      <div className="flex items-center justify-between">
        <span className="text-xs font-medium text-neutral-400">{title}</span>
        <div className="w-8 h-8 rounded-lg bg-emerald-500/15 border border-emerald-500/25 flex items-center justify-center text-emerald-400">
          <Icon className="w-4 h-4" />
        </div>
      </div>
      <div className="text-2xl font-extrabold text-white mt-2">{value}</div>
      <div className="text-xs text-neutral-400 mt-1">{subtitle}</div>
    </div>
  );
}

function DeviceRow({
  label,
  count,
  total,
  icon: Icon,
}: {
  label: string;
  count: number;
  total: number;
  icon: React.ComponentType<{ className?: string }>;
}) {
  const pct = total > 0 ? Math.round((count / total) * 100) : 0;
  return (
    <div className="space-y-1">
      <div className="flex items-center justify-between text-xs">
        <span className="flex items-center gap-2 text-neutral-300">
          <Icon className="w-3.5 h-3.5 text-emerald-400" />
          {label}
        </span>
        <span className="text-neutral-400">
          {count} ({pct}%)
        </span>
      </div>
      <div className="h-1.5 rounded-full bg-white/5 overflow-hidden">
        <div
          style={{ width: `${pct}%` }}
          className="h-full rounded-full bg-emerald-500/70"
        />
      </div>
    </div>
  );
}
