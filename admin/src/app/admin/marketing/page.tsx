'use client';

import React, { useEffect, useState, useCallback } from 'react';
import Link from 'next/link';
import { Megaphone, Tag, Bell, Trash2, Sparkles, SlidersHorizontal } from 'lucide-react';
import { apiFetch } from '@/lib/api-client';

interface CouponDoc {
  _id: string;
  code: string;
  title: string;
  discountType: 'percent' | 'flat';
  discountValue: number;
  minOrderValue: number;
  expiresAt: string;
  isActive: boolean;
}

interface NotificationDoc {
  _id: string;
  title: string;
  message: string;
  target: 'all' | 'website' | 'app';
  type: 'promo' | 'price_drop' | 'order' | 'general';
  createdAt: string;
}

export default function AdminMarketingPage() {
  const [coupons, setCoupons] = useState<CouponDoc[]>([]);
  const [notifications, setNotifications] = useState<NotificationDoc[]>([]);
  const [code, setCode] = useState('');
  const [title, setTitle] = useState('');
  const [discountType, setDiscountType] = useState<'percent' | 'flat'>('percent');
  const [discountValue, setDiscountValue] = useState(10);
  const [minOrderValue, setMinOrderValue] = useState(500);
  const [expiresAt, setExpiresAt] = useState('');

  const [notifTitle, setNotifTitle] = useState('');
  const [notifMsg, setNotifMsg] = useState('');
  const [notifTarget, setNotifTarget] = useState<'all' | 'website' | 'app'>('all');
  const [msg, setMsg] = useState('');
  const [error, setError] = useState('');

  const load = useCallback(async (signal?: AbortSignal) => {
    try {
      const [cData, nData] = await Promise.all([
        apiFetch<{ items: CouponDoc[] }>('/api/admin/coupons', { signal }),
        apiFetch<{ items: NotificationDoc[] }>('/api/admin/notifications', { signal }),
      ]);
      setCoupons(cData.items || []);
      setNotifications(nData.items || []);
      setError('');
    } catch (err) {
      if (err instanceof DOMException && err.name === 'AbortError') return;
      setError(err instanceof Error ? err.message : 'Failed to load marketing data');
    }
  }, []);

  useEffect(() => {
    const controller = new AbortController();
    void Promise.resolve().then(() => load(controller.signal));
    return () => controller.abort();
  }, [load]);

  const handleCreateCoupon = async (e: React.FormEvent) => {
    e.preventDefault();
    setError('');
    setMsg('');
    try {
      const data = await apiFetch<{ item: CouponDoc }>('/api/admin/coupons', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          code: code.trim().toUpperCase(),
          title: title.trim(),
          discountType,
          discountValue: Number(discountValue),
          minOrderValue: Number(minOrderValue),
          expiresAt,
          isActive: true,
        }),
      });
      setCoupons((prev) => [data.item, ...prev]);
      setCode('');
      setTitle('');
      setMsg(`Coupon ${data.item.code} created and synced!`);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to create coupon');
    }
  };

  const toggleCoupon = async (c: CouponDoc) => {
    try {
      const data = await apiFetch<{ item: CouponDoc }>(`/api/admin/coupons/${c._id}`, {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ isActive: !c.isActive }),
      });
      setCoupons((prev) => prev.map((x) => (x._id === c._id ? data.item : x)));
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to toggle coupon');
    }
  };

  const deleteCoupon = async (id: string) => {
    if (!confirm('Delete this coupon?')) return;
    try {
      await apiFetch(`/api/admin/coupons/${id}`, { method: 'DELETE' });
      setCoupons((prev) => prev.filter((x) => x._id !== id));
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Delete failed');
    }
  };

  const handleSendNotif = async (e: React.FormEvent) => {
    e.preventDefault();
    setError('');
    setMsg('');
    try {
      const data = await apiFetch<{ item: NotificationDoc }>('/api/admin/notifications', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          title: notifTitle,
          message: notifMsg,
          target: notifTarget,
          type: 'promo',
        }),
      });
      setNotifications((prev) => [data.item, ...prev]);
      setNotifTitle('');
      setNotifMsg('');
      setMsg('Push notification dispatched to Website & Flutter App!');
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to send notification');
    }
  };

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl font-bold text-white flex items-center gap-2">
            <Megaphone className="w-6 h-6 text-emerald-400" />
            Marketing Management
          </h1>
          <p className="text-sm text-neutral-400 mt-1">
            Manage coupons, promotional push notifications, festival banners, and popups.
          </p>
        </div>
        <div className="flex gap-2">
          <Link href="/admin/festivals" className="inline-flex items-center gap-1.5 px-3 py-2 rounded-xl bg-emerald-500/15 text-emerald-300 text-xs font-semibold">
            <Sparkles className="w-3.5 h-3.5" /> Festival Banners
          </Link>
          <Link href="/admin/content" className="inline-flex items-center gap-1.5 px-3 py-2 rounded-xl bg-white/5 text-neutral-300 text-xs font-semibold">
            <SlidersHorizontal className="w-3.5 h-3.5" /> Promo Popups
          </Link>
        </div>
      </div>

      {error && <div className="p-3.5 rounded-xl bg-red-500/10 border border-red-500/30 text-red-300 text-sm">{error}</div>}
      {msg && <div className="p-3.5 rounded-xl bg-emerald-500/10 border border-emerald-500/30 text-emerald-300 text-sm">{msg}</div>}

      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        {/* Coupons */}
        <div className="p-5 rounded-2xl bg-[#0b1911] border border-emerald-500/15 space-y-4">
          <h2 className="text-sm font-bold text-white flex items-center gap-2">
            <Tag className="w-4 h-4 text-emerald-400" /> Coupons &amp; Discounts
          </h2>
          <form onSubmit={handleCreateCoupon} className="space-y-3">
            <div className="grid grid-cols-2 gap-3">
              <input required value={code} onChange={(e) => setCode(e.target.value)} placeholder="Code (e.g. KSR10)" className="px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white uppercase" />
              <input required value={title} onChange={(e) => setTitle(e.target.value)} placeholder="Offer Title" className="px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white" />
            </div>
            <div className="grid grid-cols-3 gap-3">
              <select value={discountType} onChange={(e) => setDiscountType(e.target.value as 'percent' | 'flat')} className="px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white">
                <option value="percent">% Off</option>
                <option value="flat">Flat ₹ Off</option>
              </select>
              <input type="number" min={1} value={discountValue} onChange={(e) => setDiscountValue(Number(e.target.value))} placeholder="Value" className="px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white" />
              <input type="number" min={0} value={minOrderValue} onChange={(e) => setMinOrderValue(Number(e.target.value))} placeholder="Min Order ₹" className="px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white" />
            </div>
            <div className="flex gap-3">
              <input type="date" value={expiresAt} onChange={(e) => setExpiresAt(e.target.value)} className="flex-1 px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white" />
              <button type="submit" className="px-4 py-2 rounded-xl bg-emerald-600 hover:bg-emerald-500 text-white text-sm font-semibold cursor-pointer">Add Coupon</button>
            </div>
          </form>

          <div className="space-y-2 pt-2">
            {coupons.map((c) => (
              <div key={c._id} className="p-3 rounded-xl bg-black/25 border border-white/5 flex items-center justify-between text-xs">
                <div>
                  <span className="font-bold text-emerald-300">{c.code}</span>
                  <span className="text-neutral-300 ml-2">{c.title}</span>
                  <div className="text-neutral-500 mt-0.5">
                    {c.discountType === 'percent' ? `${c.discountValue}% off` : `₹${c.discountValue} off`} • Min ₹{c.minOrderValue}
                  </div>
                </div>
                <div className="flex items-center gap-2">
                  <button onClick={() => void toggleCoupon(c)} className={`px-2 py-1 rounded-lg cursor-pointer ${c.isActive ? 'bg-emerald-500/15 text-emerald-300' : 'bg-white/5 text-neutral-400'}`}>
                    {c.isActive ? 'Active' : 'Paused'}
                  </button>
                  <button onClick={() => void deleteCoupon(c._id)} className="p-1.5 text-red-400 hover:bg-red-500/10 rounded-lg cursor-pointer">
                    <Trash2 className="w-3.5 h-3.5" />
                  </button>
                </div>
              </div>
            ))}
          </div>
        </div>

        {/* Push Notifications */}
        <div className="p-5 rounded-2xl bg-[#0b1911] border border-emerald-500/15 space-y-4">
          <h2 className="text-sm font-bold text-white flex items-center gap-2">
            <Bell className="w-4 h-4 text-emerald-400" /> Push Notifications
          </h2>
          <form onSubmit={handleSendNotif} className="space-y-3">
            <input required value={notifTitle} onChange={(e) => setNotifTitle(e.target.value)} placeholder="Notification Title" className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white" />
            <textarea required rows={2} value={notifMsg} onChange={(e) => setNotifMsg(e.target.value)} placeholder="Offer or harvest announcement..." className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white" />
            <div className="flex gap-3">
              <select value={notifTarget} onChange={(e) => setNotifTarget(e.target.value as 'all' | 'website' | 'app')} className="px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white">
                <option value="all">Website + Flutter App</option>
                <option value="website">Website Only</option>
                <option value="app">Flutter App Only</option>
              </select>
              <button type="submit" className="flex-1 px-4 py-2 rounded-xl bg-emerald-600 hover:bg-emerald-500 text-white text-sm font-semibold cursor-pointer">
                Send Notification
              </button>
            </div>
          </form>

          <div className="space-y-2 pt-2 max-h-64 overflow-y-auto">
            {notifications.map((n) => (
              <div key={n._id} className="p-3 rounded-xl bg-black/25 border border-white/5 text-xs">
                <div className="flex justify-between">
                  <span className="font-semibold text-white">{n.title}</span>
                  <span className="text-[10px] uppercase text-emerald-300">{n.target}</span>
                </div>
                <p className="text-neutral-400 mt-1">{n.message}</p>
              </div>
            ))}
          </div>
        </div>
      </div>
    </div>
  );
}
