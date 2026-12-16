'use client';

import React, { useEffect, useState, useCallback } from 'react';
import { Boxes, AlertTriangle, ArrowUpCircle, ArrowDownCircle, Trash2 } from 'lucide-react';
import { apiFetch } from '@/lib/api-client';

interface InventoryProduct {
  _id: string;
  slug: string;
  title: { en: string };
  stock: boolean;
  stockQty: number;
  lowStockThreshold: number;
  damagedQty: number;
}

interface MovementDoc {
  _id: string;
  productName: string;
  type: 'in' | 'out' | 'damaged' | 'adjustment';
  quantity: number;
  previousQty: number;
  newQty: number;
  reason: string;
  performedBy: string;
  createdAt: string;
}

export default function AdminInventoryPage() {
  const [products, setProducts] = useState<InventoryProduct[]>([]);
  const [movements, setMovements] = useState<MovementDoc[]>([]);
  const [selectedId, setSelectedId] = useState('');
  const [type, setType] = useState<MovementDoc['type']>('in');
  const [quantity, setQuantity] = useState(50);
  const [threshold, setThreshold] = useState<number | ''>('');
  const [reason, setReason] = useState('');
  const [saving, setSaving] = useState(false);
  const [msg, setMsg] = useState('');
  const [error, setError] = useState('');

  const load = useCallback(async (signal?: AbortSignal) => {
    try {
      const data = await apiFetch<{ products: InventoryProduct[]; movements: MovementDoc[] }>(
        '/api/admin/inventory',
        { signal }
      );
      setProducts(data.products || []);
      setMovements(data.movements || []);
      if (data.products?.length) {
        setSelectedId((prev) => prev || data.products[0]._id);
      }
      setError('');
    } catch (err) {
      if (err instanceof DOMException && err.name === 'AbortError') return;
      setError(err instanceof Error ? err.message : 'Failed to load inventory');
    }
  }, []);

  useEffect(() => {
    const controller = new AbortController();
    void Promise.resolve().then(() => load(controller.signal));
    return () => controller.abort();
  }, [load]);

  const handleAdjust = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!selectedId) return;
    setSaving(true);
    setMsg('');
    setError('');
    try {
      const data = await apiFetch<{ product: InventoryProduct; movement: MovementDoc }>(
        '/api/admin/inventory',
        {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({
            productId: selectedId,
            type,
            quantity: Number(quantity),
            reason: reason || `Stock ${type}`,
            ...(threshold !== '' ? { lowStockThreshold: Number(threshold) } : {}),
          }),
        }
      );
      setProducts((prev) => prev.map((p) => (p._id === selectedId ? data.product : p)));
      setMovements((prev) => [data.movement, ...prev]);
      setReason('');
      setThreshold('');
      setMsg(`Inventory updated: ${data.product.title.en} now has ${data.product.stockQty} units.`);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to update inventory');
    } finally {
      setSaving(false);
    }
  };

  const lowStockItems = products.filter((p) => (p.stockQty ?? 0) <= (p.lowStockThreshold ?? 20));

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold text-white flex items-center gap-2">
          <Boxes className="w-6 h-6 text-emerald-400" />
          Inventory Management
        </h1>
        <p className="text-sm text-neutral-400 mt-1">
          Track stock-in, stock-out, damaged produce, low-stock alerts, and movement history.
        </p>
      </div>

      {error && <div className="p-3.5 rounded-xl bg-red-500/10 border border-red-500/30 text-red-300 text-sm">{error}</div>}
      {msg && <div className="p-3.5 rounded-xl bg-emerald-500/10 border border-emerald-500/30 text-emerald-300 text-sm">{msg}</div>}

      {lowStockItems.length > 0 && (
        <div className="p-4 rounded-2xl bg-amber-500/10 border border-amber-500/30 flex items-start gap-3">
          <AlertTriangle className="w-5 h-5 text-amber-400 flex-shrink-0 mt-0.5" />
          <div className="text-xs text-amber-200">
            <span className="font-bold">Low Stock Alert:</span>{' '}
            {lowStockItems.map((p) => `${p.title.en} (${p.stockQty})`).join(', ')}
          </div>
        </div>
      )}

      <form onSubmit={handleAdjust} className="p-6 rounded-2xl bg-[#0b1911] border border-emerald-500/20 grid grid-cols-1 md:grid-cols-5 gap-4 items-end">
        <div>
          <label className="block text-xs text-neutral-400 mb-1">Product</label>
          <select
            value={selectedId}
            onChange={(e) => setSelectedId(e.target.value)}
            className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
          >
            {products.map((p) => (
              <option key={p._id} value={p._id}>
                {p.title.en} ({p.stockQty} in stock)
              </option>
            ))}
          </select>
        </div>

        <div>
          <label className="block text-xs text-neutral-400 mb-1">Movement Type</label>
          <select
            value={type}
            onChange={(e) => setType(e.target.value as MovementDoc['type'])}
            className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
          >
            <option value="in">Stock In (+)</option>
            <option value="out">Stock Out (-)</option>
            <option value="damaged">Damaged / Spoiled (-)</option>
            <option value="adjustment">Set Exact Count</option>
          </select>
        </div>

        <div>
          <label className="block text-xs text-neutral-400 mb-1">Quantity</label>
          <input
            type="number"
            min={0}
            required
            value={quantity}
            onChange={(e) => setQuantity(Number(e.target.value))}
            className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
          />
        </div>

        <div>
          <label className="block text-xs text-neutral-400 mb-1">Reason / Note</label>
          <input
            value={reason}
            onChange={(e) => setReason(e.target.value)}
            placeholder="Harvest batch / dispatch"
            className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
          />
        </div>

        <button
          type="submit"
          disabled={saving}
          className="px-4 py-2 rounded-xl bg-emerald-600 hover:bg-emerald-500 text-white text-sm font-semibold cursor-pointer disabled:opacity-50"
        >
          {saving ? 'Saving...' : 'Record Movement'}
        </button>
      </form>

      {/* Current Stock Table */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4">
        {products.map((p) => {
          const isLow = (p.stockQty ?? 0) <= (p.lowStockThreshold ?? 20);
          return (
            <div key={p._id} className="p-4 rounded-2xl bg-[#0b1911] border border-emerald-500/15 space-y-2">
              <div className="flex items-center justify-between">
                <span className="font-semibold text-white text-sm">{p.title.en}</span>
                <span className={`text-[11px] px-2 py-0.5 rounded-full ${isLow ? 'bg-amber-500/15 text-amber-300' : 'bg-emerald-500/15 text-emerald-300'}`}>
                  {isLow ? 'Low Stock' : 'Healthy'}
                </span>
              </div>
              <div className="flex items-center justify-between text-xs text-neutral-400">
                <span>Available: <strong className="text-white">{p.stockQty}</strong></span>
                <span>Damaged: <strong className="text-red-300">{p.damagedQty || 0}</strong></span>
                <span>Alert @ {p.lowStockThreshold}</span>
              </div>
            </div>
          );
        })}
      </div>

      {/* Movement History */}
      <div className="p-5 rounded-2xl bg-[#0b1911] border border-emerald-500/15 space-y-3">
        <h2 className="text-sm font-bold text-white">Inventory Movement History</h2>
        {movements.length === 0 ? (
          <p className="text-xs text-neutral-400">No inventory movements recorded yet.</p>
        ) : (
          <div className="space-y-2">
            {movements.map((m) => (
              <div key={m._id} className="flex items-center justify-between p-3 rounded-xl bg-black/25 border border-white/5 text-xs">
                <div className="flex items-center gap-2.5">
                  {m.type === 'in' ? (
                    <ArrowUpCircle className="w-4 h-4 text-emerald-400" />
                  ) : m.type === 'damaged' ? (
                    <Trash2 className="w-4 h-4 text-red-400" />
                  ) : (
                    <ArrowDownCircle className="w-4 h-4 text-amber-400" />
                  )}
                  <div>
                    <span className="font-semibold text-white">{m.productName}</span>
                    <span className="text-neutral-400 ml-2">({m.type.toUpperCase()} {m.quantity}) — {m.reason}</span>
                  </div>
                </div>
                <div className="text-neutral-400">
                  {m.previousQty} → <strong className="text-white">{m.newQty}</strong>
                </div>
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  );
}
