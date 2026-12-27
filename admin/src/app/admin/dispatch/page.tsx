'use client';

import React, { useCallback, useEffect, useState } from 'react';
import Link from 'next/link';
import {
  AlertTriangle,
  Check,
  ClipboardCopy,
  PackageCheck,
  Printer,
  RefreshCw,
  Truck,
} from 'lucide-react';

interface VarietyRow {
  productName: string;
  variant: string;
  totalQty: number;
  orderCount: number;
}

interface ZoneOrderRow {
  _id: string;
  orderNumber: string;
  customerName: string;
  customerPhone: string;
  deliveryAddress: string;
  status: string;
  totalAmount: number;
  itemsSummary: string;
}

interface ZoneGroup {
  zone: string;
  totalQty: number;
  orderCount: number;
  orders: ZoneOrderRow[];
}

interface LowStockRow {
  _id: string;
  slug: string;
  name: string;
  stock: boolean;
  stockQty: number;
}

interface DispatchSheetData {
  generatedAt: string;
  scope: string;
  totalOrders: number;
  totalPieces: number;
  byVariety: VarietyRow[];
  byZone: ZoneGroup[];
  lowStockProducts: LowStockRow[];
}

export default function AdminDispatchPage() {
  const [scope, setScope] = useState<'active' | 'today'>('active');
  const [data, setData] = useState<DispatchSheetData | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [copied, setCopied] = useState(false);

  const load = useCallback(async () => {
    setLoading(true);
    try {
      const res = await fetch(`/api/admin/dispatch-sheet?scope=${scope}`);
      const json = await res.json();
      if (!res.ok) throw new Error(json.error || 'Failed to load dispatch sheet');
      setData(json);
      setError('');
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to load dispatch sheet');
    } finally {
      setLoading(false);
    }
  }, [scope]);

  useEffect(() => {
    void load();
  }, [load]);

  const copyWhatsAppSummary = async () => {
    if (!data) return;
    const lines: string[] = [
      `🥥 *KSR COCONUTS — 5:30 AM HARVEST DISPATCH SHEET*`,
      `📅 ${new Date(data.generatedAt).toLocaleString()}`,
      `📦 Total Orders: *${data.totalOrders}* | Total Coconuts: *${data.totalPieces} pcs*`,
      '',
      '*By Variety:*',
      ...data.byVariety.map(
        (v) => `• ${v.productName} (${v.variant}): *${v.totalQty} pcs* (${v.orderCount} orders)`
      ),
      '',
      '*By Delivery Zone:*',
      ...data.byZone.map(
        (z) => `🚚 ${z.zone}: *${z.totalQty} pcs* (${z.orderCount} orders)`
      ),
    ];

    await navigator.clipboard.writeText(lines.join('\n'));
    setCopied(true);
    setTimeout(() => setCopied(false), 2500);
  };

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl font-bold text-white">Daily Harvest Dispatch Sheet</h1>
          <p className="text-sm text-emerald-200/70">
            One-tap packing summary by coconut variety and delivery zone for the 5:30 AM harvest.
          </p>
        </div>

        <div className="flex flex-wrap items-center gap-2 print:hidden">
          <select
            value={scope}
            onChange={(e) => setScope(e.target.value as 'active' | 'today')}
            className="rounded-xl bg-[#0B291B] border border-emerald-500/30 px-3 py-2 text-sm text-white"
          >
            <option value="active">All Active Orders</option>
            <option value="today">Today&apos;s Orders Only</option>
          </select>
          <button
            onClick={() => void load()}
            className="inline-flex items-center gap-2 rounded-xl border border-emerald-500/35 bg-emerald-500/15 px-3.5 py-2 text-sm font-semibold text-emerald-200 hover:bg-emerald-500/25"
          >
            <RefreshCw className={`w-4 h-4 ${loading ? 'animate-spin' : ''}`} />
            Refresh
          </button>
          <button
            onClick={() => void copyWhatsAppSummary()}
            disabled={!data}
            className="inline-flex items-center gap-2 rounded-xl bg-emerald-500 px-4 py-2 text-sm font-bold text-[#073B25] hover:bg-emerald-400 disabled:opacity-50"
          >
            {copied ? <Check className="w-4 h-4" /> : <ClipboardCopy className="w-4 h-4" />}
            {copied ? 'Copied for WhatsApp!' : 'Copy WhatsApp Sheet'}
          </button>
          <button
            onClick={() => window.print()}
            className="inline-flex items-center gap-2 rounded-xl border border-emerald-500/35 bg-[#0A2418] px-3.5 py-2 text-sm font-semibold text-white hover:bg-emerald-500/20"
          >
            <Printer className="w-4 h-4" />
            Print
          </button>
        </div>
      </div>

      {error && (
        <div className="rounded-xl border border-red-500/40 bg-red-500/10 p-4 text-sm text-red-200">
          {error}
        </div>
      )}

      {loading || !data ? (
        <div className="rounded-2xl border border-emerald-500/20 bg-[#0A2418] p-8 text-center text-emerald-200/70">
          Generating harvest dispatch sheet...
        </div>
      ) : (
        <>
          {/* KPIs */}
          <div className="grid grid-cols-1 gap-4 sm:grid-cols-3">
            <div className="rounded-2xl border border-emerald-500/25 bg-[#0A2418] p-5">
              <p className="text-xs font-semibold uppercase text-emerald-300">Active Orders</p>
              <p className="mt-1 text-3xl font-extrabold text-white">{data.totalOrders}</p>
            </div>
            <div className="rounded-2xl border border-emerald-500/25 bg-[#0A2418] p-5">
              <p className="text-xs font-semibold uppercase text-emerald-300">Total Pieces to Pack</p>
              <p className="mt-1 text-3xl font-extrabold text-lime-300">{data.totalPieces} pcs</p>
            </div>
            <div className="rounded-2xl border border-emerald-500/25 bg-[#0A2418] p-5">
              <p className="text-xs font-semibold uppercase text-emerald-300">Delivery Zones</p>
              <p className="mt-1 text-3xl font-extrabold text-white">{data.byZone.length}</p>
            </div>
          </div>

          {/* Automated Low-Stock & Restock Banner Status */}
          {data.lowStockProducts.length > 0 && (
            <div className="rounded-2xl border border-amber-400/40 bg-amber-500/10 p-5 space-y-3">
              <div className="flex flex-wrap items-center justify-between gap-3">
                <div className="flex items-center gap-2 text-amber-300 font-bold">
                  <AlertTriangle className="w-5 h-5" />
                  Low-Stock &amp; Out-of-Stock Alerts ({data.lowStockProducts.length})
                </div>
                <Link
                  href="/admin/products"
                  className="text-xs font-bold text-amber-200 underline hover:text-white"
                >
                  Restock in Products (Auto-triggers &quot;Fresh Batch Restocked!&quot; Banner) →
                </Link>
              </div>
              <div className="flex flex-wrap gap-2">
                {data.lowStockProducts.map((p) => (
                  <span
                    key={p._id}
                    className="rounded-lg border border-amber-400/30 bg-[#0A2418] px-3 py-1.5 text-xs font-semibold text-amber-100"
                  >
                    {p.name}: {p.stock ? `${p.stockQty} left` : 'Out of Stock'}
                  </span>
                ))}
              </div>
            </div>
          )}

          {/* By Coconut Variety */}
          <div className="rounded-2xl border border-emerald-500/25 bg-[#0A2418] p-5 space-y-4">
            <div className="flex items-center gap-2 text-lg font-bold text-white">
              <PackageCheck className="w-5 h-5 text-emerald-400" />
              Packing Totals by Variety
            </div>
            {data.byVariety.length === 0 ? (
              <p className="text-sm text-emerald-200/70">No active items to pack.</p>
            ) : (
              <div className="overflow-x-auto">
                <table className="w-full text-left text-sm">
                  <thead className="border-b border-emerald-500/20 text-xs uppercase text-emerald-300">
                    <tr>
                      <th className="py-2 pr-4">Product</th>
                      <th className="py-2 pr-4">Variant</th>
                      <th className="py-2 pr-4">Total Pieces</th>
                      <th className="py-2">Orders</th>
                    </tr>
                  </thead>
                  <tbody className="divide-y divide-emerald-500/10 text-emerald-50">
                    {data.byVariety.map((v, i) => (
                      <tr key={`${v.productName}-${v.variant}-${i}`}>
                        <td className="py-2.5 pr-4 font-semibold">{v.productName}</td>
                        <td className="py-2.5 pr-4 text-emerald-200/80">{v.variant}</td>
                        <td className="py-2.5 pr-4 font-bold text-lime-300">{v.totalQty} pcs</td>
                        <td className="py-2.5">{v.orderCount}</td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            )}
          </div>

          {/* By Delivery Zone */}
          <div className="space-y-4">
            <div className="flex items-center gap-2 text-lg font-bold text-white">
              <Truck className="w-5 h-5 text-emerald-400" />
              Zone-Wise Dispatch Breakdown
            </div>
            {data.byZone.map((z) => (
              <div
                key={z.zone}
                className="rounded-2xl border border-emerald-500/25 bg-[#0A2418] p-5 space-y-3"
              >
                <div className="flex flex-wrap items-center justify-between gap-2 border-b border-emerald-500/15 pb-3">
                  <h3 className="text-base font-bold text-white">{z.zone}</h3>
                  <span className="rounded-full bg-emerald-500/20 px-3 py-1 text-xs font-bold text-lime-300">
                    {z.totalQty} pcs • {z.orderCount} order(s)
                  </span>
                </div>
                <div className="grid gap-2">
                  {z.orders.map((o) => (
                    <div
                      key={o._id}
                      className="flex flex-wrap items-center justify-between gap-2 rounded-xl bg-[#071D13] p-3 text-xs"
                    >
                      <div>
                        <span className="font-bold text-emerald-300">#{o.orderNumber}</span>{' '}
                        <span className="font-semibold text-white">• {o.customerName}</span>{' '}
                        {o.customerPhone && (
                          <span className="text-emerald-200/70">({o.customerPhone})</span>
                        )}
                        <p className="mt-1 text-emerald-100/90">{o.itemsSummary}</p>
                        {o.deliveryAddress && (
                          <p className="mt-0.5 text-emerald-200/60">{o.deliveryAddress}</p>
                        )}
                      </div>
                      <div className="text-right">
                        <span className="rounded-md bg-emerald-500/20 px-2 py-0.5 font-semibold uppercase text-emerald-200">
                          {o.status}
                        </span>
                        <p className="mt-1 font-bold text-white">₹{o.totalAmount}</p>
                      </div>
                    </div>
                  ))}
                </div>
              </div>
            ))}
          </div>
        </>
      )}
    </div>
  );
}
