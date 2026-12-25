'use client';

import React, { useEffect, useState, useCallback } from 'react';
import { Plus, Pencil, Trash2, Check, X } from 'lucide-react';

interface ZoneDoc {
  _id: string;
  key: string;
  name: { en: string; te: string };
  distance: string;
  baseFee: number;
  freeQty: number;
  minOrderQty?: number;
  perPieceCharge?: number;
  orderRequirement?: string;
  minOrderValue?: number;
  pinCodes?: string[];
  timeRange: string;
  truckTime: string;
  isActive: boolean;
  showInApp?: boolean;
  sortOrder: number;
}

const ZONE_RULE_DEFAULTS: Record<string, { minOrderQty: number; perPieceCharge: number; orderRequirement: string }> = {
  local: { minOrderQty: 50, perPieceCharge: 2, orderRequirement: 'Same-day delivery' },
  rajahmundry: { minOrderQty: 800, perPieceCharge: 2, orderRequirement: 'Order 1 day in advance' },
  kakinada: { minOrderQty: 800, perPieceCharge: 2, orderRequirement: 'Order 1 day in advance' },
  amalapuram: { minOrderQty: 800, perPieceCharge: 2, orderRequirement: 'Order 1 day in advance' },
  yanam: { minOrderQty: 800, perPieceCharge: 3, orderRequirement: 'Order 1 day in advance' },
  samalkot: { minOrderQty: 50, perPieceCharge: 2, orderRequirement: 'Confirm delivery schedule' },
  westGodavari: { minOrderQty: 50, perPieceCharge: 2, orderRequirement: 'Confirm delivery schedule' },
};

function getZoneRule(z: ZoneDoc) {
  const def = ZONE_RULE_DEFAULTS[z.key];
  return {
    minOrderQty: z.minOrderQty ?? def?.minOrderQty ?? 50,
    perPieceCharge: z.perPieceCharge ?? def?.perPieceCharge ?? 2,
    orderRequirement: z.orderRequirement?.trim() || def?.orderRequirement || 'Same-day delivery',
  };
}

const EMPTY_ZONE = {
  key: '',
  nameEn: '',
  nameTe: '',
  distance: 'approx. 10 km',
  baseFee: 50,
  freeQty: 100,
  minOrderQty: 50,
  perPieceCharge: 2,
  orderRequirement: 'Same-day delivery',
  minOrderValue: 0,
  pinCodesText: '',
  timeRange: '1-2 Hours',
  truckTime: '1-3 Hours',
  isActive: true,
  showInApp: true,
  sortOrder: 0,
};

export default function AdminDeliveryPage() {
  const [zones, setZones] = useState<ZoneDoc[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [showForm, setShowForm] = useState(false);
  const [editingId, setEditingId] = useState<string | null>(null);
  const [form, setForm] = useState(EMPTY_ZONE);
  const [saving, setSaving] = useState(false);

  const load = useCallback(async (signal?: AbortSignal) => {
    try {
      const res = await fetch('/api/admin/delivery', { signal });
      const data = await res.json();
      if (!res.ok) throw new Error(data.error || 'Failed to load zones');
      setZones(data.items || []);
      setError('');
    } catch (err) {
      if (err instanceof DOMException && err.name === 'AbortError') return;
      setError(err instanceof Error ? err.message : 'Failed to load');
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    const controller = new AbortController();
    void Promise.resolve().then(() => load(controller.signal));
    return () => controller.abort();
  }, [load]);

  const openCreate = () => {
    setEditingId(null);
    setForm({ ...EMPTY_ZONE, sortOrder: zones.length + 1 });
    setShowForm(true);
  };

  const openEdit = (zone: ZoneDoc) => {
    const rule = getZoneRule(zone);
    setEditingId(zone._id);
    setForm({
      key: zone.key,
      nameEn: zone.name.en,
      nameTe: zone.name.te || '',
      distance: zone.distance,
      baseFee: zone.baseFee,
      freeQty: zone.freeQty,
      minOrderQty: rule.minOrderQty,
      perPieceCharge: rule.perPieceCharge,
      orderRequirement: rule.orderRequirement,
      minOrderValue: zone.minOrderValue ?? 0,
      pinCodesText: (zone.pinCodes || []).join(', '),
      timeRange: zone.timeRange,
      truckTime: zone.truckTime,
      isActive: zone.isActive,
      showInApp: zone.showInApp ?? true,
      sortOrder: zone.sortOrder,
    });
    setShowForm(true);
  };

  const handleSave = async (e: React.FormEvent) => {
    e.preventDefault();
    setSaving(true);
    setError('');
    const pinCodes = form.pinCodesText
      .split(/[,\s]+/)
      .map((s) => s.trim())
      .filter(Boolean);
    const payload = {
      key: form.key.trim(),
      name: { en: form.nameEn.trim(), te: form.nameTe.trim() },
      distance: form.distance.trim(),
      baseFee: Number(form.baseFee),
      freeQty: Number(form.freeQty),
      minOrderQty: Number(form.minOrderQty),
      perPieceCharge: Number(form.perPieceCharge),
      orderRequirement: form.orderRequirement.trim(),
      minOrderValue: Number(form.minOrderValue),
      pinCodes,
      timeRange: form.timeRange.trim(),
      truckTime: form.truckTime.trim(),
      isActive: form.isActive,
      showInApp: form.showInApp,
      sortOrder: Number(form.sortOrder),
    };

    try {
      const url = editingId ? `/api/admin/delivery/${editingId}` : '/api/admin/delivery';
      const method = editingId ? 'PATCH' : 'POST';
      const res = await fetch(url, {
        method,
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(payload),
      });
      const data = await res.json();
      if (!res.ok) throw new Error(data.error || 'Save failed');
      setShowForm(false);
      await load();
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Save failed');
    } finally {
      setSaving(false);
    }
  };

  const handleToggleShowInApp = async (zone: ZoneDoc) => {
    const nextVal = !(zone.showInApp ?? true);
    setZones((prev) => prev.map((z) => (z._id === zone._id ? { ...z, showInApp: nextVal } : z)));
    try {
      const res = await fetch(`/api/admin/delivery/${zone._id}`, {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ showInApp: nextVal }),
      });
      if (!res.ok) throw new Error('Failed to update app visibility');
    } catch (err) {
      setZones((prev) => prev.map((z) => (z._id === zone._id ? { ...z, showInApp: !nextVal } : z)));
      setError(err instanceof Error ? err.message : 'Failed to update app visibility');
    }
  };

  const handleDelete = async (id: string) => {
    if (!confirm('Delete this delivery zone?')) return;
    try {
      const res = await fetch(`/api/admin/delivery/${id}`, { method: 'DELETE' });
      if (!res.ok) throw new Error('Delete failed');
      await load();
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Delete failed');
    }
  };

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl font-bold text-white">Delivery Zones</h1>
          <p className="text-sm text-neutral-400 mt-1">
            Configure delivery fees, free-delivery thresholds, and ETA per region.
          </p>
        </div>
        <button
          onClick={openCreate}
          className="inline-flex items-center gap-2 px-4 py-2.5 rounded-xl bg-emerald-600 hover:bg-emerald-500 text-white text-sm font-semibold cursor-pointer"
        >
          <Plus className="w-4 h-4" />
          <span>Add Zone</span>
        </button>
      </div>

      {error && (
        <div className="p-3.5 rounded-xl bg-red-500/10 border border-red-500/30 text-red-300 text-sm">
          {error}
        </div>
      )}

      {showForm && (
        <form
          onSubmit={handleSave}
          className="p-6 rounded-2xl bg-[#0b1911] border border-emerald-500/25 space-y-4"
        >
          <div className="flex items-center justify-between">
            <h2 className="text-lg font-semibold text-white">
              {editingId ? 'Edit Delivery Zone' : 'New Delivery Zone'}
            </h2>
            <button
              type="button"
              onClick={() => setShowForm(false)}
              className="p-1.5 text-neutral-400 hover:text-white"
            >
              <X className="w-5 h-5" />
            </button>
          </div>

          <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
            <div>
              <label className="block text-xs text-neutral-400 mb-1">Zone Key</label>
              <input
                required
                value={form.key}
                onChange={(e) => setForm({ ...form, key: e.target.value })}
                className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
                placeholder="rajahmundry"
              />
            </div>
            <div>
              <label className="block text-xs text-neutral-400 mb-1">Name (English)</label>
              <input
                required
                value={form.nameEn}
                onChange={(e) => setForm({ ...form, nameEn: e.target.value })}
                className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
              />
            </div>
            <div>
              <label className="block text-xs text-neutral-400 mb-1">Name (Telugu)</label>
              <input
                value={form.nameTe}
                onChange={(e) => setForm({ ...form, nameTe: e.target.value })}
                className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
              />
            </div>
          </div>

          <div className="grid grid-cols-2 md:grid-cols-5 gap-4">
            <div>
              <label className="block text-xs text-neutral-400 mb-1">Distance</label>
              <input
                required
                value={form.distance}
                onChange={(e) => setForm({ ...form, distance: e.target.value })}
                className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
              />
            </div>
            <div>
              <label className="block text-xs text-neutral-400 mb-1">Base Fee (₹)</label>
              <input
                type="number"
                required
                value={form.baseFee}
                onChange={(e) => setForm({ ...form, baseFee: Number(e.target.value) })}
                className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
              />
            </div>
            <div>
              <label className="block text-xs text-neutral-400 mb-1">Free Qty</label>
              <input
                type="number"
                required
                value={form.freeQty}
                onChange={(e) => setForm({ ...form, freeQty: Number(e.target.value) })}
                className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
              />
            </div>
            <div>
              <label className="block text-xs text-neutral-400 mb-1">Time Range</label>
              <input
                required
                value={form.timeRange}
                onChange={(e) => setForm({ ...form, timeRange: e.target.value })}
                className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
              />
            </div>
            <div>
              <label className="block text-xs text-neutral-400 mb-1">Truck Time</label>
              <input
                required
                value={form.truckTime}
                onChange={(e) => setForm({ ...form, truckTime: e.target.value })}
                className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
              />
            </div>
          </div>

          <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
            <div>
              <label className="block text-xs text-neutral-400 mb-1">Minimum Order (pieces)</label>
              <input
                type="number"
                min={1}
                required
                value={form.minOrderQty}
                onChange={(e) => setForm({ ...form, minOrderQty: Number(e.target.value) })}
                className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
              />
            </div>
            <div>
              <label className="block text-xs text-neutral-400 mb-1">Delivery Charge (₹/piece)</label>
              <input
                type="number"
                min={0}
                step="0.5"
                required
                value={form.perPieceCharge}
                onChange={(e) => setForm({ ...form, perPieceCharge: Number(e.target.value) })}
                className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
              />
            </div>
            <div>
              <label className="block text-xs text-neutral-400 mb-1">Order Requirement</label>
              <input
                required
                value={form.orderRequirement}
                onChange={(e) => setForm({ ...form, orderRequirement: e.target.value })}
                placeholder="e.g., Order 1 day in advance"
                className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
              />
            </div>
          </div>

          <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
            <div>
              <label className="block text-xs text-neutral-400 mb-1">Minimum Order Value (₹)</label>
              <input
                type="number"
                min={0}
                value={form.minOrderValue}
                onChange={(e) => setForm({ ...form, minOrderValue: Number(e.target.value) })}
                className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
              />
            </div>
            <div>
              <label className="block text-xs text-neutral-400 mb-1">Available PIN Codes (comma separated)</label>
              <input
                value={form.pinCodesText}
                onChange={(e) => setForm({ ...form, pinCodesText: e.target.value })}
                placeholder="533238, 533236, 533101"
                className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
              />
            </div>
          </div>

          <div className="flex flex-wrap items-center gap-6">
            <label className="inline-flex items-center gap-2 text-sm text-neutral-200 cursor-pointer">
              <input
                type="checkbox"
                checked={form.isActive}
                onChange={(e) => setForm({ ...form, isActive: e.target.checked })}
              />
              <span>Active on storefront</span>
            </label>
            <label className="inline-flex items-center gap-2 text-sm text-neutral-200 cursor-pointer">
              <input
                type="checkbox"
                checked={form.showInApp}
                onChange={(e) => setForm({ ...form, showInApp: e.target.checked })}
              />
              <span>Show in Flutter App</span>
            </label>
          </div>

          <div className="flex justify-end gap-3">
            <button
              type="button"
              onClick={() => setShowForm(false)}
              className="px-4 py-2 rounded-xl bg-white/5 text-sm text-neutral-300"
            >
              Cancel
            </button>
            <button
              type="submit"
              disabled={saving}
              className="inline-flex items-center gap-2 px-4 py-2 rounded-xl bg-emerald-600 hover:bg-emerald-500 text-sm font-semibold text-white cursor-pointer disabled:opacity-50"
            >
              <Check className="w-4 h-4" />
              <span>{saving ? 'Saving...' : 'Save Zone'}</span>
            </button>
          </div>
        </form>
      )}

      {loading ? (
        <div className="text-sm text-neutral-400">Loading delivery zones...</div>
      ) : (
        <div className="overflow-x-auto rounded-2xl border border-emerald-500/15 bg-[#0b1911]">
          <table className="w-full text-left text-sm">
            <thead className="bg-black/25 text-xs uppercase text-neutral-400">
              <tr>
                <th className="px-4 py-3">Delivery Zone</th>
                <th className="px-4 py-3">Distance</th>
                <th className="px-4 py-3">Minimum Order</th>
                <th className="px-4 py-3">Delivery Charge</th>
                <th className="px-4 py-3">Order Requirement</th>
                <th className="px-4 py-3">Show in App</th>
                <th className="px-4 py-3">ETA</th>
                <th className="px-4 py-3 text-right">Actions</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-white/5">
              {zones.map((z) => {
                const rule = getZoneRule(z);
                const shownInApp = z.showInApp ?? true;
                return (
                  <tr key={z._id} className="hover:bg-white/[0.02]">
                    <td className="px-4 py-3">
                      <div className="font-semibold text-white">{z.name.en}</div>
                      <div className="text-xs text-neutral-400">{z.key}</div>
                    </td>
                    <td className="px-4 py-3 text-neutral-300">{z.distance}</td>
                    <td className="px-4 py-3 text-white font-medium">{rule.minOrderQty} pieces</td>
                    <td className="px-4 py-3 text-emerald-300 font-semibold">₹{rule.perPieceCharge}/piece</td>
                    <td className="px-4 py-3">
                      <span className="inline-flex items-center px-2.5 py-1 rounded-lg text-xs font-medium bg-emerald-500/10 text-emerald-200 border border-emerald-500/20">
                        {rule.orderRequirement}
                      </span>
                    </td>
                    <td className="px-4 py-3">
                      <button
                        type="button"
                        onClick={() => handleToggleShowInApp(z)}
                        role="switch"
                        aria-checked={shownInApp}
                        className={`inline-flex items-center gap-2 px-2.5 py-1 rounded-full text-xs font-bold border transition-colors cursor-pointer ${
                          shownInApp
                            ? 'bg-emerald-500/20 border-emerald-500/40 text-emerald-300'
                            : 'bg-white/5 border-white/10 text-neutral-400'
                        }`}
                      >
                        <span
                          className={`w-2.5 h-2.5 rounded-full transition-colors ${
                            shownInApp ? 'bg-emerald-400' : 'bg-neutral-500'
                          }`}
                        />
                        {shownInApp ? 'ON' : 'OFF'}
                      </button>
                    </td>
                    <td className="px-4 py-3 text-neutral-300">{z.timeRange}</td>
                    <td className="px-4 py-3 text-right space-x-2">
                      <button
                        onClick={() => openEdit(z)}
                        className="p-1.5 rounded-lg text-neutral-400 hover:text-white hover:bg-white/5 cursor-pointer"
                      >
                        <Pencil className="w-4 h-4" />
                      </button>
                      <button
                        onClick={() => handleDelete(z._id)}
                        className="p-1.5 rounded-lg text-red-400 hover:bg-red-500/10 cursor-pointer"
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
  );
}
