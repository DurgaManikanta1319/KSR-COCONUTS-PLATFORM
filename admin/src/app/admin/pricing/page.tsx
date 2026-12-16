'use client';

import React, { useEffect, useState, useCallback } from 'react';
import { IndianRupee, History, Bell, Save, Clock } from 'lucide-react';
import { apiFetch } from '@/lib/api-client';

interface PricingProduct {
  _id: string;
  slug: string;
  title: { en: string };
  price: string;
  retailPrice: number;
  wholesalePrice: number;
  discountPercent: number;
  scheduledPrice?: { price: number; effectiveAt: string; applied: boolean };
}

interface PriceHistoryItem {
  _id: string;
  productName: string;
  oldPrice: string;
  newPrice: string;
  oldWholesalePrice: number;
  newWholesalePrice: number;
  reason: string;
  changedBy: string;
  createdAt: string;
}

export default function AdminPricingPage() {
  const [products, setProducts] = useState<PricingProduct[]>([]);
  const [history, setHistory] = useState<PriceHistoryItem[]>([]);
  const [selectedId, setSelectedId] = useState('');
  const [priceLabel, setPriceLabel] = useState('');
  const [retailPrice, setRetailPrice] = useState(0);
  const [wholesalePrice, setWholesalePrice] = useState(0);
  const [discountPercent, setDiscountPercent] = useState(0);
  const [schedPrice, setSchedPrice] = useState(0);
  const [schedDate, setSchedDate] = useState('');
  const [reason, setReason] = useState('');
  const [notifyPriceDrop, setNotifyPriceDrop] = useState(false);
  const [saving, setSaving] = useState(false);
  const [msg, setMsg] = useState('');
  const [error, setError] = useState('');

  const syncForm = (p: PricingProduct) => {
    setSelectedId(p._id);
    setPriceLabel(p.price);
    setRetailPrice(p.retailPrice || 0);
    setWholesalePrice(p.wholesalePrice || 0);
    setDiscountPercent(p.discountPercent || 0);
    setSchedPrice(p.scheduledPrice?.price || 0);
    setSchedDate(p.scheduledPrice?.effectiveAt || '');
  };

  const load = useCallback(async (signal?: AbortSignal) => {
    try {
      const data = await apiFetch<{ products: PricingProduct[]; history: PriceHistoryItem[] }>(
        '/api/admin/pricing',
        { signal }
      );
      setProducts(data.products || []);
      setHistory(data.history || []);
      if (data.products?.length) {
        setSelectedId((prev) => {
          if (prev) return prev;
          const first = data.products[0];
          setPriceLabel(first.price);
          setRetailPrice(first.retailPrice || 0);
          setWholesalePrice(first.wholesalePrice || 0);
          setDiscountPercent(first.discountPercent || 0);
          return first._id;
        });
      }
      setError('');
    } catch (err) {
      if (err instanceof DOMException && err.name === 'AbortError') return;
      setError(err instanceof Error ? err.message : 'Failed to load pricing');
    }
  }, []);

  useEffect(() => {
    const controller = new AbortController();
    void Promise.resolve().then(() => load(controller.signal));
    return () => controller.abort();
  }, [load]);

  const handleSelect = (id: string) => {
    const p = products.find((item) => item._id === id);
    if (p) syncForm(p);
  };

  const handleSave = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!selectedId) return;
    setSaving(true);
    setMsg('');
    setError('');
    try {
      const data = await apiFetch<{ product: PricingProduct; historyEntry: PriceHistoryItem }>(
        '/api/admin/pricing',
        {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({
            productId: selectedId,
            price: priceLabel,
            retailPrice: Number(retailPrice),
            wholesalePrice: Number(wholesalePrice),
            discountPercent: Number(discountPercent),
            reason: reason || 'Instant price update',
            notifyPriceDrop,
            scheduledPrice: schedDate
              ? { price: Number(schedPrice), effectiveAt: schedDate, applied: false }
              : undefined,
          }),
        }
      );
      setProducts((prev) => prev.map((p) => (p._id === selectedId ? data.product : p)));
      setHistory((prev) => [data.historyEntry, ...prev]);
      setReason('');
      setNotifyPriceDrop(false);
      setMsg('Price updated & synced across Website and Flutter App!');
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to update price');
    } finally {
      setSaving(false);
    }
  };

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold text-white flex items-center gap-2">
          <IndianRupee className="w-6 h-6 text-emerald-400" />
          Price Management
        </h1>
        <p className="text-sm text-neutral-400 mt-1">
          Manage retail &amp; wholesale pricing, discounts, scheduled changes, and price-drop alerts.
        </p>
      </div>

      {error && <div className="p-3.5 rounded-xl bg-red-500/10 border border-red-500/30 text-red-300 text-sm">{error}</div>}
      {msg && <div className="p-3.5 rounded-xl bg-emerald-500/10 border border-emerald-500/30 text-emerald-300 text-sm">{msg}</div>}

      <form onSubmit={handleSave} className="p-6 rounded-2xl bg-[#0b1911] border border-emerald-500/20 space-y-4">
        <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
          <div>
            <label className="block text-xs text-neutral-400 mb-1">Product</label>
            <select
              value={selectedId}
              onChange={(e) => handleSelect(e.target.value)}
              className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
            >
              {products.map((p) => (
                <option key={p._id} value={p._id}>{p.title.en} ({p.price})</option>
              ))}
            </select>
          </div>
          <div>
            <label className="block text-xs text-neutral-400 mb-1">Display Price Label</label>
            <input
              required
              value={priceLabel}
              onChange={(e) => setPriceLabel(e.target.value)}
              placeholder="₹35 / piece"
              className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
            />
          </div>
          <div>
            <label className="block text-xs text-neutral-400 mb-1">Discount (%)</label>
            <input
              type="number"
              min={0}
              max={90}
              value={discountPercent}
              onChange={(e) => setDiscountPercent(Number(e.target.value))}
              className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
            />
          </div>
        </div>

        <div className="grid grid-cols-1 md:grid-cols-4 gap-4">
          <div>
            <label className="block text-xs text-neutral-400 mb-1">Retail Price (₹)</label>
            <input
              type="number"
              min={0}
              value={retailPrice}
              onChange={(e) => setRetailPrice(Number(e.target.value))}
              className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
            />
          </div>
          <div>
            <label className="block text-xs text-neutral-400 mb-1">Wholesale Price (₹)</label>
            <input
              type="number"
              min={0}
              value={wholesalePrice}
              onChange={(e) => setWholesalePrice(Number(e.target.value))}
              className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
            />
          </div>
          <div>
            <label className="block text-xs text-neutral-400 mb-1 flex items-center gap-1">
              <Clock className="w-3 h-3" /> Scheduled Price (₹)
            </label>
            <input
              type="number"
              min={0}
              value={schedPrice}
              onChange={(e) => setSchedPrice(Number(e.target.value))}
              className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
            />
          </div>
          <div>
            <label className="block text-xs text-neutral-400 mb-1">Effective Date/Time</label>
            <input
              type="datetime-local"
              value={schedDate}
              onChange={(e) => setSchedDate(e.target.value)}
              className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
            />
          </div>
        </div>

        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 pt-2">
          <div className="flex-1 flex flex-col sm:flex-row sm:items-center gap-4">
            <input
              value={reason}
              onChange={(e) => setReason(e.target.value)}
              placeholder="Reason for price change (optional)"
              className="flex-1 px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
            />
            <label className="inline-flex items-center gap-2 text-xs text-amber-300 cursor-pointer">
              <input
                type="checkbox"
                checked={notifyPriceDrop}
                onChange={(e) => setNotifyPriceDrop(e.target.checked)}
              />
              <Bell className="w-3.5 h-3.5" />
              Send price-drop notification
            </label>
          </div>
          <button
            type="submit"
            disabled={saving}
            className="inline-flex items-center gap-2 px-5 py-2.5 rounded-xl bg-emerald-600 hover:bg-emerald-500 text-white text-sm font-semibold cursor-pointer disabled:opacity-50"
          >
            <Save className="w-4 h-4" />
            <span>{saving ? 'Updating...' : 'Update Price'}</span>
          </button>
        </div>
      </form>

      <div className="p-5 rounded-2xl bg-[#0b1911] border border-emerald-500/15 space-y-3">
        <h2 className="text-sm font-bold text-white flex items-center gap-2">
          <History className="w-4 h-4 text-emerald-400" />
          Price History
        </h2>
        {history.length === 0 ? (
          <p className="text-xs text-neutral-400">No price changes recorded yet.</p>
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full text-xs text-left">
              <thead>
                <tr className="text-neutral-400 border-b border-white/10">
                  <th className="py-2 pr-4">Product</th>
                  <th className="py-2 pr-4">Old Price</th>
                  <th className="py-2 pr-4">New Price</th>
                  <th className="py-2 pr-4">Wholesale</th>
                  <th className="py-2 pr-4">Reason</th>
                  <th className="py-2">Date</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-white/5">
                {history.map((h) => (
                  <tr key={h._id}>
                    <td className="py-2.5 pr-4 font-semibold text-white">{h.productName}</td>
                    <td className="py-2.5 pr-4 text-neutral-400">{h.oldPrice}</td>
                    <td className="py-2.5 pr-4 text-emerald-300 font-semibold">{h.newPrice}</td>
                    <td className="py-2.5 pr-4 text-neutral-300">
                      ₹{h.oldWholesalePrice} → ₹{h.newWholesalePrice}
                    </td>
                    <td className="py-2.5 pr-4 text-neutral-400">{h.reason}</td>
                    <td className="py-2.5 text-neutral-500">
                      {new Date(h.createdAt).toLocaleString()}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </div>
    </div>
  );
}
