'use client';

import React, { useEffect, useState, useCallback, useMemo } from 'react';
import {
  QrCode,
  Check,
  XCircle,
  Trash2,
  Copy,
  MessageSquare,
  CheckCircle2,
  Save,
  CreditCard,
  RefreshCw,
} from 'lucide-react';
import { UpiQrCode, buildUpiUri } from '@/components/UpiQrCode';

interface PaymentOrderDoc {
  _id: string;
  orderRef: string;
  productName: string;
  unitPrice: number;
  quantity: number;
  totalAmount: number;
  upiId: string;
  customerName: string;
  customerPhone: string;
  utrNumber: string;
  paymentGateway?: 'upi_manual' | 'cashfree' | 'whatsapp';
  gatewayOrderId?: string;
  status: 'pending_verification' | 'verified' | 'rejected';
  createdAt: string;
}

interface CatalogProduct {
  _id: string;
  slug: string;
  title: { en: string };
  price: string;
}

function parsePrice(priceLabel: string): number {
  const m = priceLabel.match(/(\d+(?:\.\d+)?)/);
  return m ? Number(m[1]) : 0;
}

export default function AdminPaymentsPage() {
  const [orders, setOrders] = useState<PaymentOrderDoc[]>([]);
  const [products, setProducts] = useState<CatalogProduct[]>([]);
  const [upiId, setUpiId] = useState('9989152333@ybl');
  const [payeeName, setPayeeName] = useState('KSR COCONUTS');
  const [fullSettings, setFullSettings] = useState<Record<string, unknown> | null>(null);

  // POS Quick Collect state
  const [selectedSlug, setSelectedSlug] = useState('');
  const [quantity, setQuantity] = useState(50);
  const [customRate, setCustomRate] = useState(35);
  const [customerName, setCustomerName] = useState('');
  const [customerPhone, setCustomerPhone] = useState('');
  const [savingUpi, setSavingUpi] = useState(false);
  const [recording, setRecording] = useState(false);
  const [copied, setCopied] = useState(false);
  const [msg, setMsg] = useState('');
  const [error, setError] = useState('');
  const [filter, setFilter] = useState<'all' | PaymentOrderDoc['status']>('all');
  const [gatewayFilter, setGatewayFilter] = useState<'all' | 'cashfree' | 'upi_manual'>('all');
  const [syncingId, setSyncingId] = useState<string | null>(null);

  const loadAll = useCallback(async (signal?: AbortSignal) => {
    try {
      const [payRes, prodRes, setRes] = await Promise.all([
        fetch('/api/admin/payments', { signal }),
        fetch('/api/admin/products', { signal }),
        fetch('/api/admin/settings', { signal }),
      ]);
      const [payData, prodData, setData] = await Promise.all([
        payRes.json(),
        prodRes.json(),
        setRes.json(),
      ]);
      if (!payRes.ok) throw new Error(payData.error || 'Failed to load payments');
      setOrders(payData.items || []);
      const prods: CatalogProduct[] = prodData.items || [];
      setProducts(prods);
      if (prods.length > 0) {
        setSelectedSlug((prev) => {
          if (prev) return prev;
          setCustomRate(parsePrice(prods[0].price) || 35);
          return prods[0].slug;
        });
      }
      if (setData.settings) {
        setFullSettings(setData.settings);
        setUpiId(setData.settings.upi?.upiId || '9989152333@ybl');
        setPayeeName(setData.settings.upi?.payeeName || 'KSR COCONUTS');
      }
      setError('');
    } catch (err) {
      if (err instanceof DOMException && err.name === 'AbortError') return;
      setError(err instanceof Error ? err.message : 'Failed to load');
    }
  }, []);

  useEffect(() => {
    const controller = new AbortController();
    void Promise.resolve().then(() => loadAll(controller.signal));

    const onSync = (ev: Event) => {
      const detail = (ev as CustomEvent<{ resource?: string }>).detail;
      if (!detail?.resource || detail.resource === 'payments' || detail.resource === 'products') {
        void loadAll();
      }
    };
    window.addEventListener('ksr:sync', onSync);
    return () => {
      controller.abort();
      window.removeEventListener('ksr:sync', onSync);
    };
  }, [loadAll]);

  const selectedProduct = useMemo(
    () => products.find((p) => p.slug === selectedSlug) || products[0],
    [products, selectedSlug]
  );

  const posTotal = Math.max(1, quantity) * Math.max(0, customRate);
  const posUpiUri = buildUpiUri({
    upiId,
    payeeName,
    amount: posTotal,
    note: `${selectedProduct?.title.en || 'Coconuts'} x${quantity}`,
  });

  const handleProductChange = (slug: string) => {
    setSelectedSlug(slug);
    const p = products.find((item) => item.slug === slug);
    if (p) setCustomRate(parsePrice(p.price) || 0);
  };

  const handleSaveDefaultUpi = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!fullSettings) return;
    setSavingUpi(true);
    setMsg('');
    try {
      const res = await fetch('/api/admin/settings', {
        method: 'PUT',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          ...fullSettings,
          upi: { upiId: upiId.trim(), payeeName: payeeName.trim() },
        }),
      });
      if (!res.ok) throw new Error('Failed to save UPI settings');
      setMsg(`Default UPI ID updated to ${upiId.trim()}`);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Save failed');
    } finally {
      setSavingUpi(false);
    }
  };

  const handleRecordPosOrder = async () => {
    setRecording(true);
    setMsg('');
    try {
      const res = await fetch('/api/admin/payments', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          orderRef: `KSR-${Date.now().toString().slice(-6)}`,
          productSlug: selectedProduct?.slug || '',
          productName: selectedProduct?.title.en || 'Custom Coconut Order',
          unitPrice: customRate,
          quantity,
          totalAmount: posTotal,
          upiId,
          customerName: customerName || 'Walk-in / Phone Order',
          customerPhone,
          status: 'pending_verification',
        }),
      });
      const data = await res.json();
      if (!res.ok) throw new Error(data.error || 'Failed to create payment order');
      setCustomerName('');
      setCustomerPhone('');
      setMsg('Payment request recorded! Verify once received in your UPI app.');
      if (data.item) {
        setOrders((prev) => [data.item, ...prev]);
      } else {
        await loadAll();
      }
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed');
    } finally {
      setRecording(false);
    }
  };

  const updateStatus = async (id: string, status: PaymentOrderDoc['status']) => {
    setError('');
    try {
      const res = await fetch(`/api/admin/payments/${id}`, {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ status }),
      });
      const data = await res.json();
      if (!res.ok) throw new Error(data.error || 'Failed to update status');
      setOrders((prev) => prev.map((o) => (o._id === id ? data.item || { ...o, status } : o)));
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to update status');
    }
  };

  const handleDelete = async (id: string) => {
    if (!confirm('Delete this payment record?')) return;
    setError('');
    try {
      const res = await fetch(`/api/admin/payments/${id}`, { method: 'DELETE' });
      if (!res.ok) {
        const data = await res.json().catch(() => ({}));
        throw new Error(data.error || 'Failed to delete payment record');
      }
      setOrders((prev) => prev.filter((o) => o._id !== id));
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to delete');
    }
  };

  const syncCashfreeStatus = async (order: PaymentOrderDoc) => {
    const cfOrderId = order.gatewayOrderId || order.orderRef;
    setSyncingId(order._id);
    setError('');
    setMsg('');
    try {
      const res = await fetch('/api/public/cashfree/verify', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ orderId: cfOrderId }),
      });
      const data = await res.json();
      if (!res.ok) throw new Error(data.error || 'Cashfree sync failed');
      setMsg(
        data.paid
          ? `Cashfree confirmed PAID for ${order.orderRef}!`
          : `Cashfree status for ${order.orderRef}: ${data.orderStatus || 'PENDING'}`
      );
      await loadAll();
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Cashfree sync failed');
    } finally {
      setSyncingId(null);
    }
  };

  const verifiedTotal = orders
    .filter((o) => o.status === 'verified')
    .reduce((sum, o) => sum + Number(o.totalAmount || 0), 0);

  const cashfreeTotal = orders
    .filter((o) => o.paymentGateway === 'cashfree' && o.status === 'verified')
    .reduce((sum, o) => sum + Number(o.totalAmount || 0), 0);

  const filtered = orders.filter((o) => {
    if (filter !== 'all' && o.status !== filter) return false;
    if (gatewayFilter === 'cashfree') return o.paymentGateway === 'cashfree';
    if (gatewayFilter === 'upi_manual') return o.paymentGateway !== 'cashfree';
    return true;
  });

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
        <div>
          <h1 className="text-2xl font-bold text-white flex items-center gap-2.5">
            <QrCode className="w-6 h-6 text-emerald-400" />
            <span>UPI Payments &amp; Quick Collect</span>
          </h1>
          <p className="text-sm text-neutral-400 mt-1">
            Receive payments directly to your default UPI ID with 0% gateway fees.
          </p>
        </div>

        <div className="flex flex-wrap gap-3">
          <div className="px-4 py-2.5 rounded-2xl bg-indigo-500/10 border border-indigo-500/25 text-right">
            <div className="text-[11px] uppercase text-indigo-300/80 font-semibold">
              Cashfree Live Paid
            </div>
            <div className="text-xl font-extrabold text-indigo-300">
              ₹{cashfreeTotal.toLocaleString('en-IN')}
            </div>
          </div>
          <div className="px-4 py-2.5 rounded-2xl bg-emerald-500/10 border border-emerald-500/25 text-right">
            <div className="text-[11px] uppercase text-emerald-300/80 font-semibold">
              Total Verified Received
            </div>
            <div className="text-xl font-extrabold text-emerald-300">
              ₹{verifiedTotal.toLocaleString('en-IN')}
            </div>
          </div>
        </div>
      </div>

      {error && (
        <div className="p-3.5 rounded-xl bg-red-500/10 border border-red-500/30 text-red-300 text-sm">
          {error}
        </div>
      )}
      {msg && (
        <div className="p-3.5 rounded-xl bg-emerald-500/10 border border-emerald-500/30 text-emerald-300 text-sm">
          {msg}
        </div>
      )}

      {/* Default UPI Config */}
      <form
        onSubmit={handleSaveDefaultUpi}
        className="p-5 rounded-2xl bg-[#0b1911] border border-emerald-500/15 grid grid-cols-1 md:grid-cols-3 gap-4 items-end"
      >
        <div>
          <label className="block text-xs text-neutral-400 mb-1">Default Receiving UPI ID</label>
          <input
            required
            value={upiId}
            onChange={(e) => setUpiId(e.target.value)}
            placeholder="9989152333@ybl"
            className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white font-mono"
          />
        </div>
        <div>
          <label className="block text-xs text-neutral-400 mb-1">Payee / Business Name</label>
          <input
            required
            value={payeeName}
            onChange={(e) => setPayeeName(e.target.value)}
            className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
          />
        </div>
        <button
          type="submit"
          disabled={savingUpi}
          className="inline-flex items-center justify-center gap-2 px-4 py-2.5 rounded-xl bg-emerald-600 hover:bg-emerald-500 text-white text-sm font-semibold cursor-pointer disabled:opacity-50"
        >
          <Save className="w-4 h-4" />
          <span>{savingUpi ? 'Saving...' : 'Save Default UPI'}</span>
        </button>
      </form>

      {/* Quick Collect Terminal: Select Product & Qty -> Proceed to Pay */}
      <div className="p-6 rounded-2xl bg-[#0b1911] border border-emerald-500/20 grid grid-cols-1 lg:grid-cols-12 gap-6 items-center">
        <div className="lg:col-span-7 space-y-4">
          <h2 className="text-base font-semibold text-white">
            Create Payment QR (Select Product &amp; Quantity)
          </h2>

          <div className="grid grid-cols-1 sm:grid-cols-3 gap-3">
            <div className="sm:col-span-2">
              <label className="block text-xs text-neutral-400 mb-1">Product</label>
              <select
                value={selectedSlug}
                onChange={(e) => handleProductChange(e.target.value)}
                className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
              >
                {products.map((p) => (
                  <option key={p._id} value={p.slug}>
                    {p.title.en} ({p.price})
                  </option>
                ))}
              </select>
            </div>
            <div>
              <label className="block text-xs text-neutral-400 mb-1">Unit Rate (₹)</label>
              <input
                type="number"
                min={0}
                value={customRate}
                onChange={(e) => setCustomRate(Number(e.target.value) || 0)}
                className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
              />
            </div>
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-3 gap-3">
            <div>
              <label className="block text-xs text-neutral-400 mb-1">Quantity</label>
              <input
                type="number"
                min={1}
                value={quantity}
                onChange={(e) => setQuantity(Math.max(1, Number(e.target.value) || 1))}
                className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm font-bold text-white"
              />
            </div>
            <div>
              <label className="block text-xs text-neutral-400 mb-1">Customer Name</label>
              <input
                placeholder="Optional"
                value={customerName}
                onChange={(e) => setCustomerName(e.target.value)}
                className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
              />
            </div>
            <div>
              <label className="block text-xs text-neutral-400 mb-1">Phone</label>
              <input
                placeholder="Optional"
                value={customerPhone}
                onChange={(e) => setCustomerPhone(e.target.value)}
                className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
              />
            </div>
          </div>

          <div className="p-4 rounded-xl bg-black/30 border border-white/10 flex items-center justify-between">
            <div className="text-xs text-neutral-400">
              {quantity} × ₹{customRate} → <span className="font-mono text-emerald-300">{upiId}</span>
            </div>
            <div className="text-2xl font-extrabold text-emerald-300">
              ₹{posTotal.toLocaleString('en-IN')}
            </div>
          </div>

          <div className="flex flex-wrap gap-3">
            <button
              type="button"
              onClick={handleRecordPosOrder}
              disabled={recording}
              className="px-4 py-2.5 rounded-xl bg-emerald-600 hover:bg-emerald-500 text-white text-xs font-bold cursor-pointer disabled:opacity-50"
            >
              {recording ? 'Recording...' : 'Record Pending Payment'}
            </button>
            <a
              href={`https://wa.me/${
                customerPhone ? customerPhone.replace(/\D/g, '') : '919989152333'
              }?text=${encodeURIComponent(
                `🌴 KSR COCONUTS™ Payment Request\nItem: ${
                  selectedProduct?.title.en || 'Coconuts'
                } x ${quantity}\nAmount: ₹${posTotal}\nPay via UPI ID: ${upiId}\nUPI Link: ${posUpiUri}`
              )}`}
              target="_blank"
              rel="noopener noreferrer"
              className="inline-flex items-center gap-1.5 px-4 py-2.5 rounded-xl bg-white/5 hover:bg-white/10 text-xs font-semibold text-neutral-200 border border-white/10"
            >
              <MessageSquare className="w-3.5 h-3.5 text-emerald-400" />
              <span>Send on WhatsApp</span>
            </a>
          </div>
        </div>

        <div className="lg:col-span-5 flex flex-col items-center justify-center p-4 rounded-2xl bg-black/25 border border-white/5 space-y-2.5">
          <UpiQrCode upiUri={posUpiUri} size={185} />
          <div className="text-xs text-neutral-300 font-semibold">
            Scan to Pay ₹{posTotal.toLocaleString('en-IN')}
          </div>
          <button
            type="button"
            onClick={() => {
              navigator.clipboard?.writeText(upiId);
              setCopied(true);
              setTimeout(() => setCopied(false), 1500);
            }}
            className="inline-flex items-center gap-1.5 text-xs font-mono text-emerald-300 bg-emerald-500/10 px-3 py-1 rounded-full border border-emerald-500/20 cursor-pointer"
          >
            <span>{upiId}</span>
            {copied ? <Check className="w-3 h-3" /> : <Copy className="w-3 h-3" />}
          </button>
        </div>
      </div>

      {/* Payments Ledger */}
      <div className="space-y-3">
        <div className="flex flex-wrap items-center justify-between gap-3">
          <h2 className="text-base font-semibold text-white">Live Cashfree &amp; UPI Orders</h2>
          <div className="flex flex-wrap gap-2">
            {(
              [
                { id: 'all', label: 'All Gateways' },
                { id: 'cashfree', label: 'Cashfree Live' },
                { id: 'upi_manual', label: 'UPI Manual' },
              ] as const
            ).map((g) => (
              <button
                key={g.id}
                onClick={() => setGatewayFilter(g.id)}
                className={`px-3 py-1.5 rounded-xl text-xs font-semibold cursor-pointer ${
                  gatewayFilter === g.id
                    ? 'bg-indigo-500/20 text-indigo-300 border border-indigo-500/30'
                    : 'bg-white/5 text-neutral-400 hover:text-white'
                }`}
              >
                {g.label}
              </button>
            ))}
            {(['all', 'pending_verification', 'verified', 'rejected'] as const).map((s) => (
              <button
                key={s}
                onClick={() => setFilter(s)}
                className={`px-3 py-1.5 rounded-xl text-xs font-semibold capitalize cursor-pointer ${
                  filter === s
                    ? 'bg-emerald-500/20 text-emerald-300 border border-emerald-500/30'
                    : 'bg-white/5 text-neutral-400 hover:text-white'
                }`}
              >
                {s.replace('_', ' ')}
              </button>
            ))}
          </div>
        </div>

        {filtered.length === 0 ? (
          <div className="p-8 rounded-2xl bg-[#0b1911] border border-white/10 text-center text-sm text-neutral-400">
            No payment orders found for this filter.
          </div>
        ) : (
          <div className="overflow-x-auto rounded-2xl border border-emerald-500/15 bg-[#0b1911]">
            <table className="w-full text-left text-sm">
              <thead className="bg-black/25 text-xs uppercase text-neutral-400">
                <tr>
                  <th className="px-4 py-3">Ref / Gateway</th>
                  <th className="px-4 py-3">Customer</th>
                  <th className="px-4 py-3">Product × Qty</th>
                  <th className="px-4 py-3">Amount</th>
                  <th className="px-4 py-3">UTR / CF ID &amp; Status</th>
                  <th className="px-4 py-3 text-right">Verify / Sync</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-white/5">
                {filtered.map((o) => {
                  const isCf = o.paymentGateway === 'cashfree';
                  return (
                    <tr key={o._id} className="hover:bg-white/[0.02]">
                      <td className="px-4 py-3">
                        <div className="font-mono text-xs text-emerald-300">{o.orderRef}</div>
                        <span
                          className={`mt-1 inline-flex items-center gap-1 text-[10px] font-bold uppercase px-2 py-0.5 rounded-full ${
                            isCf
                              ? 'bg-indigo-500/20 text-indigo-300 border border-indigo-500/30'
                              : 'bg-emerald-500/15 text-emerald-300 border border-emerald-500/25'
                          }`}
                        >
                          {isCf && <CreditCard className="w-2.5 h-2.5" />}
                          {isCf ? 'Cashfree' : 'UPI QR'}
                        </span>
                      </td>
                      <td className="px-4 py-3">
                        <div className="font-semibold text-white">{o.customerName}</div>
                        <div className="text-xs text-neutral-400">{o.customerPhone || '—'}</div>
                      </td>
                      <td className="px-4 py-3 text-neutral-300">
                        {o.productName} × {o.quantity}
                      </td>
                      <td className="px-4 py-3 font-bold text-emerald-300">
                        ₹{Number(o.totalAmount).toLocaleString('en-IN')}
                      </td>
                      <td className="px-4 py-3">
                        <div className="text-xs font-mono text-neutral-300">
                          {o.utrNumber || o.gatewayOrderId || 'No UTR'}
                        </div>
                        <span className="text-[10px] uppercase px-2 py-0.5 rounded-full bg-white/5 text-neutral-300">
                          {o.status.replace('_', ' ')}
                        </span>
                      </td>
                      <td className="px-4 py-3 text-right space-x-1">
                        {isCf && (
                          <button
                            onClick={() => syncCashfreeStatus(o)}
                            disabled={syncingId === o._id}
                            className="p-1.5 rounded-lg text-indigo-300 hover:bg-indigo-500/15 cursor-pointer disabled:opacity-50"
                            title="Sync Live Status from Cashfree"
                          >
                            <RefreshCw className={`w-4 h-4 ${syncingId === o._id ? 'animate-spin' : ''}`} />
                          </button>
                        )}
                        <button
                          onClick={() => updateStatus(o._id, 'verified')}
                          className="p-1.5 rounded-lg text-emerald-400 hover:bg-emerald-500/10 cursor-pointer"
                          title="Mark Verified / Paid"
                        >
                          <CheckCircle2 className="w-4 h-4" />
                        </button>
                        <button
                          onClick={() => updateStatus(o._id, 'rejected')}
                          className="p-1.5 rounded-lg text-amber-400 hover:bg-amber-500/10 cursor-pointer"
                          title="Reject"
                        >
                          <XCircle className="w-4 h-4" />
                        </button>
                        <button
                          onClick={() => handleDelete(o._id)}
                          className="p-1.5 rounded-lg text-red-400 hover:bg-red-500/10 cursor-pointer"
                          title="Delete"
                        >
                          <Trash2 className="w-4 h-4" />
                        </button>
                      </td>
                    </tr>
                  );
                })}
              </tbody>
            </table>
          </div>
        )}
      </div>
    </div>
  );
}
