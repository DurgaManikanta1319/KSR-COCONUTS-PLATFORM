'use client';

import React, { useEffect, useState, useCallback } from 'react';
import { UserCheck, Activity, Smartphone, ShieldCheck, RefreshCw } from 'lucide-react';
import { apiFetch } from '@/lib/api-client';

interface TrafficPayload {
  days: number;
  traffic: {
    byType: { _id: string; count: number }[];
    byDevice: { _id: string; count: number }[];
    uniqueSessions: number;
    topPaths: { _id: string; count: number }[];
    dailyTraffic: { _id: string; count: number }[];
  };
  logins: {
    byMethod: { _id: string; count: number }[];
    byKind: { _id: string; count: number }[];
    successVsFail: { _id: boolean; count: number }[];
    recentLogins: {
      _id: string;
      kind?: string;
      email: string;
      phone?: string;
      name?: string;
      authMethod?: string;
      otpVerified?: boolean;
      device?: string;
      success: boolean;
      ip: string;
      reason: string;
      createdAt: string;
    }[];
    recentCustomers: {
      _id: string;
      name: string;
      phone: string;
      segment: string;
      totalOrders: number;
      totalSpent: number;
      updatedAt: string;
    }[];
  };
}

export default function AdminTrafficLoginsPage() {
  const [days, setDays] = useState<number>(30);
  const [data, setData] = useState<TrafficPayload | null>(null);
  const [error, setError] = useState('');

  const load = useCallback(async (d: number, signal?: AbortSignal) => {
    try {
      const res = await apiFetch<TrafficPayload>(`/api/admin/traffic?days=${d}`, { signal });
      setData(res);
      setError('');
    } catch (err) {
      if (err instanceof DOMException && err.name === 'AbortError') return;
      setError(err instanceof Error ? err.message : 'Failed to load traffic & logins');
    }
  }, []);

  useEffect(() => {
    const controller = new AbortController();
    void load(days, controller.signal);
    const interval = setInterval(() => void load(days), 15000);
    const onSync = () => void load(days);
    window.addEventListener('ksr:sync', onSync);
    return () => {
      controller.abort();
      clearInterval(interval);
      window.removeEventListener('ksr:sync', onSync);
    };
  }, [days, load]);

  const totalEvents = data?.traffic.byType.reduce((s, x) => s + x.count, 0) ?? 0;
  const totalLogins = data?.logins.successVsFail.reduce((s, x) => s + x.count, 0) ?? 0;
  const customerLogins = data?.logins.byKind.find((k) => k._id === 'customer')?.count ?? 0;

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl font-extrabold text-white tracking-tight">Traffic &amp; Logins</h1>
          <p className="text-sm text-neutral-400">
            Live app &amp; web traffic, customer OTP logins, emergency logins, and biometric unlocks from MongoDB
          </p>
        </div>
        <div className="flex items-center gap-2">
          {[1, 7, 30, 90].map((d) => (
            <button
              key={d}
              onClick={() => setDays(d)}
              className={`px-3 py-1.5 rounded-xl text-xs font-bold transition ${
                days === d
                  ? 'bg-emerald-500 text-neutral-950'
                  : 'bg-[#0b1911] border border-emerald-500/20 text-neutral-300'
              }`}
            >
              {d === 1 ? '24h' : `${d}d`}
            </button>
          ))}
          <button
            onClick={() => void load(days)}
            className="p-2 rounded-xl bg-emerald-500/15 border border-emerald-500/30 text-emerald-300"
            title="Refresh"
          >
            <RefreshCw className="w-4 h-4" />
          </button>
        </div>
      </div>

      {error && (
        <div className="p-4 rounded-2xl bg-red-500/10 border border-red-500/30 text-red-300 text-sm">
          {error}
        </div>
      )}

      {data && (
        <>
          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
            <div className="p-5 rounded-2xl bg-[#0b1911] border border-emerald-500/20">
              <div className="flex items-center gap-2 text-xs text-neutral-400">
                <Activity className="w-4 h-4 text-emerald-400" /> Total Traffic Events
              </div>
              <div className="text-2xl font-extrabold text-white mt-2">{totalEvents}</div>
              <div className="text-xs text-emerald-400 mt-1">{data.traffic.uniqueSessions} unique sessions</div>
            </div>
            <div className="p-5 rounded-2xl bg-[#0b1911] border border-emerald-500/20">
              <div className="flex items-center gap-2 text-xs text-neutral-400">
                <UserCheck className="w-4 h-4 text-amber-400" /> Total Logins
              </div>
              <div className="text-2xl font-extrabold text-white mt-2">{totalLogins}</div>
              <div className="text-xs text-amber-300 mt-1">{customerLogins} customer app logins</div>
            </div>
            <div className="p-5 rounded-2xl bg-[#0b1911] border border-emerald-500/20">
              <div className="flex items-center gap-2 text-xs text-neutral-400">
                <Smartphone className="w-4 h-4 text-emerald-400" /> By Device
              </div>
              <div className="mt-2 space-y-1 text-xs">
                {data.traffic.byDevice.map((d) => (
                  <div key={d._id} className="flex justify-between text-neutral-200">
                    <span className="capitalize">{d._id || 'unknown'}</span>
                    <span className="font-bold text-emerald-300">{d.count}</span>
                  </div>
                ))}
              </div>
            </div>
            <div className="p-5 rounded-2xl bg-[#0b1911] border border-emerald-500/20">
              <div className="flex items-center gap-2 text-xs text-neutral-400">
                <ShieldCheck className="w-4 h-4 text-emerald-400" /> Auth Methods
              </div>
              <div className="mt-2 space-y-1 text-xs">
                {data.logins.byMethod.map((m) => (
                  <div key={m._id} className="flex justify-between text-neutral-200">
                    <span>{m._id}</span>
                    <span className="font-bold text-amber-300">{m.count}</span>
                  </div>
                ))}
              </div>
            </div>
          </div>

          <div className="grid grid-cols-1 lg:grid-cols-3 gap-4">
            <div className="lg:col-span-2 p-5 rounded-2xl bg-[#0b1911] border border-emerald-500/15 space-y-3">
              <h2 className="text-sm font-bold text-white">Live User &amp; Admin Logins</h2>
              <div className="overflow-x-auto max-h-[420px] overflow-y-auto">
                <table className="w-full text-left text-xs">
                  <thead className="text-neutral-400 border-b border-white/10">
                    <tr>
                      <th className="py-2 pr-3">User / Phone</th>
                      <th className="py-2 pr-3">Method</th>
                      <th className="py-2 pr-3">OTP</th>
                      <th className="py-2 pr-3">Status</th>
                      <th className="py-2">Time</th>
                    </tr>
                  </thead>
                  <tbody className="divide-y divide-white/5">
                    {data.logins.recentLogins.map((l) => (
                      <tr key={l._id}>
                        <td className="py-2.5 pr-3">
                          <div className="font-bold text-white">{l.name || l.email}</div>
                          <div className="text-[11px] text-neutral-400">{l.phone || l.email} • {l.kind || 'admin'}</div>
                        </td>
                        <td className="py-2.5 pr-3 text-neutral-300">{l.authMethod || 'password'}</td>
                        <td className="py-2.5 pr-3">
                          {l.otpVerified ? (
                            <span className="px-2 py-0.5 rounded-full bg-emerald-500/20 text-emerald-300 font-bold">Verified</span>
                          ) : (
                            <span className="px-2 py-0.5 rounded-full bg-amber-500/20 text-amber-300">Unverified</span>
                          )}
                        </td>
                        <td className="py-2.5 pr-3">
                          <span className={l.success ? 'text-emerald-400 font-bold' : 'text-red-400 font-bold'}>
                            {l.success ? 'Success' : 'Failed'}
                          </span>
                        </td>
                        <td className="py-2.5 text-neutral-400 whitespace-nowrap">
                          {new Date(l.createdAt).toLocaleString()}
                        </td>
                      </tr>
                    ))}
                    {data.logins.recentLogins.length === 0 && (
                      <tr>
                        <td colSpan={5} className="py-6 text-center text-neutral-500">
                          No logins recorded yet in this window.
                        </td>
                      </tr>
                    )}
                  </tbody>
                </table>
              </div>
            </div>

            <div className="p-5 rounded-2xl bg-[#0b1911] border border-emerald-500/15 space-y-3">
              <h2 className="text-sm font-bold text-white">Top Routes &amp; App Screens</h2>
              <div className="space-y-2">
                {data.traffic.topPaths.map((p) => (
                  <div key={p._id} className="p-2.5 rounded-xl bg-black/30 flex justify-between text-xs">
                    <span className="text-neutral-200 truncate mr-2">{p._id}</span>
                    <span className="font-bold text-emerald-300">{p.count}</span>
                  </div>
                ))}
                {data.traffic.topPaths.length === 0 && (
                  <p className="text-xs text-neutral-500">No traffic events recorded yet.</p>
                )}
              </div>
            </div>
          </div>
        </>
      )}
    </div>
  );
}
