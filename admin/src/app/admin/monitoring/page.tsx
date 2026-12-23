'use client';

import React, { useEffect, useState, useCallback } from 'react';
import {
  LayoutGrid,
  AlertTriangle,
  Clock,
  Settings,
  Database,
  Globe,
  Bell,
  RefreshCw,
} from 'lucide-react';
import { apiFetch } from '@/lib/api-client';

type TabKey =
  | 'overview'
  | 'errors'
  | 'performance'
  | 'server'
  | 'database'
  | 'uptime'
  | 'alerts';

interface MonitoringData {
  timestamp: string;
  syncVersion: number;
  overview: {
    status: string;
    uptimeSeconds: number;
    pingMs: number;
    queryLatencyMs: number;
    events24h: number;
    activeSessions15m: number;
    logins24h: number;
    errorsCount: number;
    alertsCount: number;
  };
  errors: {
    failedLogins: { _id: string; email: string; reason: string; ip: string; createdAt: string }[];
    appErrors: { _id: string; path: string; label: string; createdAt: string }[];
    rejectedPayments: { _id: string; orderRef: string; customerName: string; totalAmount: number; createdAt: string }[];
    cancelledOrders: { _id: string; orderNumber: string; customerName: string; totalAmount: number; createdAt: string }[];
  };
  performance: {
    pingMs: number;
    queryLatencyMs: number;
    heapUsedMb: number;
    heapTotalMb: number;
    rssMb: number;
    externalMb: number;
  };
  server: {
    hostname: string;
    platform: string;
    arch: string;
    nodeVersion: string;
    cpuCount: number;
    cpuModel: string;
    loadAvg: number[];
    totalMemMb: number;
    freeMemMb: number;
    uptimeSeconds: number;
  };
  database: {
    connected: boolean;
    name: string;
    pingMs: number;
    collections: number;
    objects: number;
    dataSizeMb: number;
    storageSizeMb: number;
    counts: {
      customers: number;
      orders: number;
      payments: number;
      products: number;
      inquiries: number;
    };
  };
  uptime: {
    serverUptimeSeconds: number;
    osUptimeSeconds: number;
    dbConnected: boolean;
    sseSyncVersion: number;
  };
  alerts: {
    id: string;
    severity: 'critical' | 'warning' | 'info';
    title: string;
    detail: string;
    timestamp: string;
  }[];
}

const TABS: { key: TabKey; label: string; icon: React.ComponentType<{ className?: string }> }[] = [
  { key: 'overview', label: 'Overview', icon: LayoutGrid },
  { key: 'errors', label: 'Errors', icon: AlertTriangle },
  { key: 'performance', label: 'Performance', icon: Clock },
  { key: 'server', label: 'Server', icon: Settings },
  { key: 'database', label: 'Database', icon: Database },
  { key: 'uptime', label: 'Uptime', icon: Globe },
  { key: 'alerts', label: 'Alerts', icon: Bell },
];

function formatDuration(seconds: number): string {
  const d = Math.floor(seconds / 86400);
  const h = Math.floor((seconds % 86400) / 3600);
  const m = Math.floor((seconds % 3600) / 60);
  const s = seconds % 60;
  if (d > 0) return `${d}d ${h}h ${m}m`;
  if (h > 0) return `${h}h ${m}m ${s}s`;
  return `${m}m ${s}s`;
}

export default function AdminMonitoringPage() {
  const [tab, setTab] = useState<TabKey>('overview');
  const [data, setData] = useState<MonitoringData | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  const load = useCallback(async (signal?: AbortSignal) => {
    try {
      const res = await apiFetch<MonitoringData>('/api/admin/monitoring', { signal });
      setData(res);
      setError('');
    } catch (err) {
      if (err instanceof DOMException && err.name === 'AbortError') return;
      setError(err instanceof Error ? err.message : 'Failed to load monitoring');
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    const controller = new AbortController();
    void load(controller.signal);
    const interval = setInterval(() => void load(), 15000);
    const onSync = () => void load();
    window.addEventListener('ksr:sync', onSync);
    return () => {
      controller.abort();
      clearInterval(interval);
      window.removeEventListener('ksr:sync', onSync);
    };
  }, [load]);

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl font-extrabold text-white tracking-tight">Monitoring</h1>
          <p className="text-sm text-neutral-400">
            Errors, speed, server, database, uptime and alerts — all in one place
          </p>
        </div>
        <button
          onClick={() => void load()}
          className="inline-flex items-center gap-2 px-4 py-2 rounded-xl bg-emerald-500/15 border border-emerald-500/30 text-emerald-300 text-xs font-bold hover:bg-emerald-500/25 transition"
        >
          <RefreshCw className="w-3.5 h-3.5" />
          Live Refresh
        </button>
      </div>

      {/* Tab Pill Bar matching reference screenshot */}
      <div className="inline-flex flex-wrap items-center gap-1.5 p-1.5 rounded-2xl bg-[#0e1f15] border border-emerald-500/15">
        {TABS.map((t) => {
          const Icon = t.icon;
          const active = tab === t.key;
          return (
            <button
              key={t.key}
              onClick={() => setTab(t.key)}
              className={`inline-flex items-center gap-2 px-3.5 py-2 rounded-xl text-xs font-bold transition ${
                active
                  ? 'bg-amber-400 text-neutral-950 shadow-sm'
                  : 'text-neutral-300 hover:bg-white/5 hover:text-white'
              }`}
            >
              <Icon className="w-3.5 h-3.5" />
              {t.label}
              {t.key === 'alerts' && data && data.overview.alertsCount > 0 && (
                <span className="px-1.5 py-0.5 rounded-full text-[10px] bg-red-500 text-white">
                  {data.overview.alertsCount}
                </span>
              )}
            </button>
          );
        })}
      </div>

      {error && (
        <div className="p-4 rounded-2xl bg-red-500/10 border border-red-500/30 text-red-300 text-sm">
          {error}
        </div>
      )}

      {loading && !data ? (
        <div className="p-8 rounded-2xl bg-[#0b1911] border border-emerald-500/15 text-neutral-400 text-sm">
          Loading live server & MongoDB telemetry...
        </div>
      ) : data ? (
        <>
          {tab === 'overview' && (
            <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
              <StatCard label="API & DB Status" value={data.overview.status.toUpperCase()} sub={`MongoDB Ping: ${data.overview.pingMs} ms`} accent="emerald" />
              <StatCard label="Active Sessions (15m)" value={String(data.overview.activeSessions15m)} sub={`${data.overview.events24h} events in 24h`} accent="amber" />
              <StatCard label="Logins (24h)" value={String(data.overview.logins24h)} sub="App + Admin live logins" accent="emerald" />
              <StatCard label="Errors / Alerts" value={`${data.overview.errorsCount} / ${data.overview.alertsCount}`} sub={`Query time: ${data.overview.queryLatencyMs} ms`} accent={data.overview.errorsCount > 0 ? 'red' : 'emerald'} />
            </div>
          )}

          {tab === 'errors' && (
            <div className="grid grid-cols-1 lg:grid-cols-2 gap-4">
              <div className="p-5 rounded-2xl bg-[#0b1911] border border-emerald-500/15 space-y-3">
                <h2 className="text-sm font-bold text-white">Failed Logins ({data.errors.failedLogins.length})</h2>
                {data.errors.failedLogins.length === 0 ? (
                  <p className="text-xs text-neutral-400">No failed login attempts recorded.</p>
                ) : (
                  <div className="space-y-2 max-h-72 overflow-y-auto">
                    {data.errors.failedLogins.map((f) => (
                      <div key={f._id} className="p-3 rounded-xl bg-black/30 border border-red-500/20 text-xs flex justify-between gap-2">
                        <div>
                          <div className="font-bold text-red-300">{f.email}</div>
                          <div className="text-neutral-400">{f.reason || 'Denied'} • IP: {f.ip}</div>
                        </div>
                        <div className="text-neutral-500 whitespace-nowrap">{new Date(f.createdAt).toLocaleString()}</div>
                      </div>
                    ))}
                  </div>
                )}
              </div>

              <div className="p-5 rounded-2xl bg-[#0b1911] border border-emerald-500/15 space-y-3">
                <h2 className="text-sm font-bold text-white">Rejected UPI & Cancelled Orders</h2>
                <div className="space-y-2 max-h-72 overflow-y-auto">
                  {data.errors.rejectedPayments.map((p) => (
                    <div key={p._id} className="p-3 rounded-xl bg-black/30 border border-amber-500/20 text-xs flex justify-between">
                      <span>Rejected UPI {p.orderRef} ({p.customerName})</span>
                      <span className="font-bold text-amber-300">₹{p.totalAmount}</span>
                    </div>
                  ))}
                  {data.errors.cancelledOrders.map((o) => (
                    <div key={o._id} className="p-3 rounded-xl bg-black/30 border border-red-500/20 text-xs flex justify-between">
                      <span>Cancelled {o.orderNumber} ({o.customerName})</span>
                      <span className="font-bold text-red-300">₹{o.totalAmount}</span>
                    </div>
                  ))}
                  {data.errors.rejectedPayments.length === 0 && data.errors.cancelledOrders.length === 0 && (
                    <p className="text-xs text-neutral-400">No rejected payments or cancelled orders.</p>
                  )}
                </div>
              </div>
            </div>
          )}

          {tab === 'performance' && (
            <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4">
              <StatCard label="MongoDB Ping" value={`${data.performance.pingMs} ms`} sub="Live round-trip latency" accent="emerald" />
              <StatCard label="Aggregation Latency" value={`${data.performance.queryLatencyMs} ms`} sub="Multi-collection monitoring query" accent="emerald" />
              <StatCard label="Node Heap Used" value={`${data.performance.heapUsedMb} / ${data.performance.heapTotalMb} MB`} sub={`RSS: ${data.performance.rssMb} MB`} accent="amber" />
            </div>
          )}

          {tab === 'server' && (
            <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4">
              <StatCard label="Host & OS" value={`${data.server.platform} (${data.server.arch})`} sub={data.server.hostname} accent="emerald" />
              <StatCard label="Node.js & CPUs" value={data.server.nodeVersion} sub={`${data.server.cpuCount}x ${data.server.cpuModel}`} accent="emerald" />
              <StatCard label="System Memory" value={`${data.server.freeMemMb} MB free`} sub={`Total: ${data.server.totalMemMb} MB • Load: ${data.server.loadAvg.join(', ')}`} accent="amber" />
            </div>
          )}

          {tab === 'database' && (
            <div className="space-y-4">
              <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
                <StatCard label="MongoDB Status" value={data.database.connected ? 'CONNECTED' : 'OFFLINE'} sub={`DB: ${data.database.name}`} accent={data.database.connected ? 'emerald' : 'red'} />
                <StatCard label="Collections & Docs" value={`${data.database.collections} / ${data.database.objects}`} sub={`Ping: ${data.database.pingMs} ms`} accent="emerald" />
                <StatCard label="Data Size" value={`${data.database.dataSizeMb} MB`} sub={`Storage: ${data.database.storageSizeMb} MB`} accent="amber" />
                <StatCard label="Core Records" value={`${data.database.counts.customers} Customers`} sub={`${data.database.counts.orders} Orders • ${data.database.counts.payments} UPI`} accent="emerald" />
              </div>
            </div>
          )}

          {tab === 'uptime' && (
            <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4">
              <StatCard label="API Server Uptime" value={formatDuration(data.uptime.serverUptimeSeconds)} sub="Current Node.js process" accent="emerald" />
              <StatCard label="Host OS Uptime" value={formatDuration(data.uptime.osUptimeSeconds)} sub="Underlying machine uptime" accent="emerald" />
              <StatCard label="Live SSE Sync Version" value={String(data.uptime.sseSyncVersion)} sub={data.uptime.dbConnected ? 'MongoDB + SSE Active' : 'DB Offline'} accent="amber" />
            </div>
          )}

          {tab === 'alerts' && (
            <div className="space-y-3">
              {data.alerts.length === 0 ? (
                <div className="p-6 rounded-2xl bg-[#0b1911] border border-emerald-500/15 text-emerald-300 text-sm">
                  All systems nominal — no active alerts.
                </div>
              ) : (
                data.alerts.map((a) => (
                  <div
                    key={a.id}
                    className={`p-4 rounded-2xl border flex items-start justify-between gap-4 ${
                      a.severity === 'critical'
                        ? 'bg-red-500/10 border-red-500/30 text-red-200'
                        : a.severity === 'warning'
                        ? 'bg-amber-500/10 border-amber-500/30 text-amber-200'
                        : 'bg-emerald-500/10 border-emerald-500/30 text-emerald-200'
                    }`}
                  >
                    <div>
                      <div className="text-sm font-extrabold">{a.title}</div>
                      <div className="text-xs opacity-85 mt-0.5">{a.detail}</div>
                    </div>
                    <span className="text-[11px] opacity-70 whitespace-nowrap">
                      {new Date(a.timestamp).toLocaleTimeString()}
                    </span>
                  </div>
                ))
              )}
            </div>
          )}
        </>
      ) : null}
    </div>
  );
}

function StatCard({
  label,
  value,
  sub,
  accent,
}: {
  label: string;
  value: string;
  sub: string;
  accent: 'emerald' | 'amber' | 'red';
}) {
  const color =
    accent === 'red'
      ? 'text-red-300 border-red-500/25'
      : accent === 'amber'
      ? 'text-amber-300 border-amber-500/25'
      : 'text-emerald-300 border-emerald-500/20';

  return (
    <div className={`p-5 rounded-2xl bg-[#0b1911] border ${color}`}>
      <div className="text-xs font-semibold text-neutral-400">{label}</div>
      <div className="text-xl font-extrabold text-white mt-1.5">{value}</div>
      <div className="text-xs opacity-80 mt-1">{sub}</div>
    </div>
  );
}
