'use client';

import React, { useEffect, useState, useCallback } from 'react';
import { FileSpreadsheet, Download, Printer } from 'lucide-react';
import { apiFetch } from '@/lib/api-client';

interface ReportPayload {
  period: string;
  days: number;
  orderSummary: {
    total: number;
    completed: number;
    cancelled: number;
    refundedAmount: number;
    revenue: number;
  };
  paymentSummary: {
    verifiedCount: number;
    pendingCount: number;
    rejectedCount: number;
    verifiedRevenue: number;
  };
  invoiceTotal: number;
  invoiceCount: number;
  productPerformance: { name: string; qty: number; revenue: number }[];
}

export default function AdminReportsPage() {
  const [period, setPeriod] = useState<'daily' | 'weekly' | 'monthly'>('monthly');
  const [data, setData] = useState<ReportPayload | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  const load = useCallback(async (selected: string, signal?: AbortSignal) => {
    try {
      const res = await apiFetch<ReportPayload>(`/api/admin/reports?period=${selected}`, { signal });
      setData(res);
      setError('');
    } catch (err) {
      if (err instanceof DOMException && err.name === 'AbortError') return;
      setError(err instanceof Error ? err.message : 'Failed to load reports');
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    const controller = new AbortController();
    void Promise.resolve().then(() => load(period, controller.signal));
    const onSync = () => void load(period);
    window.addEventListener('ksr:sync', onSync);
    return () => {
      controller.abort();
      window.removeEventListener('ksr:sync', onSync);
    };
  }, [period, load]);

  const exportCsv = () => {
    if (!data) return;
    const rows = [
      ['KSR Coconuts Report', data.period.toUpperCase()],
      ['Total Orders', String(data.orderSummary.total)],
      ['Completed Orders', String(data.orderSummary.completed)],
      ['Cancelled Orders', String(data.orderSummary.cancelled)],
      ['Order Revenue (INR)', String(data.orderSummary.revenue)],
      ['Refunded Amount (INR)', String(data.orderSummary.refundedAmount)],
      ['Verified UPI Revenue (INR)', String(data.paymentSummary.verifiedRevenue)],
      ['Invoices Total (INR)', String(data.invoiceTotal)],
      [],
      ['Product', 'Units Sold', 'Revenue (INR)'],
      ...data.productPerformance.map((p) => [p.name, String(p.qty), String(p.revenue)]),
    ];
    const csv = rows.map((r) => r.map((c) => `"${c.replace(/"/g, '""')}"`).join(',')).join('\n');
    const blob = new Blob([csv], { type: 'text/csv;charset=utf-8;' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = `ksr-coconuts-${period}-report-${new Date().toISOString().slice(0, 10)}.csv`;
    a.click();
    URL.revokeObjectURL(url);
  };

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 print:hidden">
        <div>
          <h1 className="text-2xl font-bold text-white flex items-center gap-2">
            <FileSpreadsheet className="w-6 h-6 text-emerald-400" />
            Reports &amp; Finance
          </h1>
          <p className="text-sm text-neutral-400 mt-1">
            Daily, weekly, and monthly sales, order, product performance, and refund reports.
          </p>
        </div>

        <div className="flex flex-wrap items-center gap-2">
          {(['daily', 'weekly', 'monthly'] as const).map((p) => (
            <button
              key={p}
              onClick={() => setPeriod(p)}
              className={`px-3 py-1.5 rounded-xl text-xs font-semibold capitalize cursor-pointer ${
                period === p ? 'bg-emerald-500/20 text-emerald-300 border border-emerald-500/30' : 'bg-white/5 text-neutral-400'
              }`}
            >
              {p}
            </button>
          ))}
          <button
            onClick={exportCsv}
            disabled={!data}
            className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-xl bg-emerald-600 hover:bg-emerald-500 text-white text-xs font-semibold cursor-pointer disabled:opacity-50"
          >
            <Download className="w-3.5 h-3.5" /> Export Excel (CSV)
          </button>
          <button
            onClick={() => window.print()}
            className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-xl bg-white/10 hover:bg-white/15 text-white text-xs font-semibold cursor-pointer"
          >
            <Printer className="w-3.5 h-3.5" /> Export PDF
          </button>
        </div>
      </div>

      {error && <div className="p-3.5 rounded-xl bg-red-500/10 border border-red-500/30 text-red-300 text-sm">{error}</div>}

      {loading && !data ? (
        <div className="text-sm text-neutral-400">Generating report...</div>
      ) : data && (
        <div className="space-y-6">
          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
            <div className="p-5 rounded-2xl bg-[#0b1911] border border-emerald-500/15">
              <div className="text-xs text-neutral-400">Order Revenue ({period})</div>
              <div className="text-2xl font-bold text-white mt-2">₹{data.orderSummary.revenue.toLocaleString('en-IN')}</div>
              <div className="text-xs text-neutral-500 mt-1">{data.orderSummary.total} orders ({data.orderSummary.completed} completed)</div>
            </div>
            <div className="p-5 rounded-2xl bg-[#0b1911] border border-emerald-500/15">
              <div className="text-xs text-neutral-400">Verified UPI Revenue</div>
              <div className="text-2xl font-bold text-emerald-300 mt-2">₹{data.paymentSummary.verifiedRevenue.toLocaleString('en-IN')}</div>
              <div className="text-xs text-neutral-500 mt-1">{data.paymentSummary.verifiedCount} verified • {data.paymentSummary.pendingCount} pending</div>
            </div>
            <div className="p-5 rounded-2xl bg-[#0b1911] border border-emerald-500/15">
              <div className="text-xs text-neutral-400">Invoiced Total</div>
              <div className="text-2xl font-bold text-white mt-2">₹{data.invoiceTotal.toLocaleString('en-IN')}</div>
              <div className="text-xs text-neutral-500 mt-1">{data.invoiceCount} invoices issued</div>
            </div>
            <div className="p-5 rounded-2xl bg-[#0b1911] border border-emerald-500/15">
              <div className="text-xs text-neutral-400">Refunds &amp; Cancellations</div>
              <div className="text-2xl font-bold text-red-300 mt-2">₹{data.orderSummary.refundedAmount.toLocaleString('en-IN')}</div>
              <div className="text-xs text-neutral-500 mt-1">{data.orderSummary.cancelled} cancelled orders</div>
            </div>
          </div>

          <div className="p-5 rounded-2xl bg-[#0b1911] border border-emerald-500/15 space-y-3">
            <h2 className="text-sm font-bold text-white">Product Performance</h2>
            {data.productPerformance.length === 0 ? (
              <p className="text-xs text-neutral-400">No product sales recorded in this period.</p>
            ) : (
              <table className="w-full text-xs text-left">
                <thead>
                  <tr className="text-neutral-400 border-b border-white/10">
                    <th className="py-2 pr-4">Product</th>
                    <th className="py-2 pr-4">Units Sold</th>
                    <th className="py-2">Revenue</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-white/5">
                  {data.productPerformance.map((p) => (
                    <tr key={p.name}>
                      <td className="py-2.5 pr-4 font-semibold text-white">{p.name}</td>
                      <td className="py-2.5 pr-4 text-neutral-300">{p.qty}</td>
                      <td className="py-2.5 text-emerald-300 font-semibold">₹{p.revenue.toLocaleString('en-IN')}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            )}
          </div>
        </div>
      )}
    </div>
  );
}
