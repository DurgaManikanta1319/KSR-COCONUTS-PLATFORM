'use client';

import React, { useEffect, useState, useCallback } from 'react';
import { Plus, Pencil, Trash2, Check, X } from 'lucide-react';

interface ProductDoc {
  _id: string;
  slug: string;
  title: { en: string; te: string };
  desc: { en: string; te: string };
  price: string;
  rating: number;
  stock: boolean;
  image: string;
  color: string;
  badge: string;
  sortOrder: number;
}

const EMPTY_FORM = {
  slug: '',
  titleEn: '',
  titleTe: '',
  descEn: '',
  descTe: '',
  price: '₹35 / piece',
  rating: 4.9,
  stock: true,
  image: '/products/tender/tender.jpg',
  color: 'from-emerald-500/10 to-teal-500/10',
  badge: 'BEST SELLER',
  sortOrder: 0,
};

export default function AdminProductsPage() {
  const [items, setItems] = useState<ProductDoc[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [editingId, setEditingId] = useState<string | null>(null);
  const [showForm, setShowForm] = useState(false);
  const [form, setForm] = useState(EMPTY_FORM);
  const [saving, setSaving] = useState(false);

  const load = useCallback(async () => {
    setLoading(true);
    setError('');
    try {
      const res = await fetch('/api/admin/products');
      const data = await res.json();
      if (!res.ok) throw new Error(data.error || 'Failed to load products');
      setItems(data.items || []);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to load');
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    load();
  }, [load]);

  const openCreate = () => {
    setEditingId(null);
    setForm({ ...EMPTY_FORM, sortOrder: items.length + 1 });
    setShowForm(true);
  };

  const openEdit = (item: ProductDoc) => {
    setEditingId(item._id);
    setForm({
      slug: item.slug,
      titleEn: item.title.en,
      titleTe: item.title.te || '',
      descEn: item.desc.en,
      descTe: item.desc.te || '',
      price: item.price,
      rating: item.rating,
      stock: item.stock,
      image: item.image,
      color: item.color,
      badge: item.badge,
      sortOrder: item.sortOrder,
    });
    setShowForm(true);
  };

  const handleSave = async (e: React.FormEvent) => {
    e.preventDefault();
    setSaving(true);
    setError('');
    const payload = {
      slug: form.slug.trim(),
      title: { en: form.titleEn.trim(), te: form.titleTe.trim() },
      desc: { en: form.descEn.trim(), te: form.descTe.trim() },
      price: form.price.trim(),
      rating: Number(form.rating),
      stock: form.stock,
      image: form.image.trim(),
      color: form.color.trim(),
      badge: form.badge.trim(),
      sortOrder: Number(form.sortOrder),
    };

    try {
      const url = editingId ? `/api/admin/products/${editingId}` : '/api/admin/products';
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

  const toggleStock = async (item: ProductDoc) => {
    try {
      await fetch(`/api/admin/products/${item._id}`, {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ stock: !item.stock }),
      });
      await load();
    } catch {
      setError('Failed to update stock');
    }
  };

  const handleDelete = async (id: string) => {
    if (!confirm('Delete this product?')) return;
    try {
      const res = await fetch(`/api/admin/products/${id}`, { method: 'DELETE' });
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
          <h1 className="text-2xl font-bold text-white">Products</h1>
          <p className="text-sm text-neutral-400 mt-1">
            Add, edit, or toggle stock for your coconut catalog.
          </p>
        </div>
        <button
          onClick={openCreate}
          className="inline-flex items-center gap-2 px-4 py-2.5 rounded-xl bg-emerald-600 hover:bg-emerald-500 text-white text-sm font-semibold cursor-pointer"
        >
          <Plus className="w-4 h-4" />
          <span>Add Product</span>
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
              {editingId ? 'Edit Product' : 'New Product'}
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
              <label className="block text-xs text-neutral-400 mb-1">Slug (unique ID)</label>
              <input
                required
                value={form.slug}
                onChange={(e) => setForm({ ...form, slug: e.target.value })}
                className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
                placeholder="tender"
              />
            </div>
            <div>
              <label className="block text-xs text-neutral-400 mb-1">Price Label</label>
              <input
                required
                value={form.price}
                onChange={(e) => setForm({ ...form, price: e.target.value })}
                className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
                placeholder="₹35 / piece"
              />
            </div>
            <div>
              <label className="block text-xs text-neutral-400 mb-1">Badge</label>
              <input
                value={form.badge}
                onChange={(e) => setForm({ ...form, badge: e.target.value })}
                className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
                placeholder="BEST SELLER"
              />
            </div>
          </div>

          <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
            <div>
              <label className="block text-xs text-neutral-400 mb-1">Title (English)</label>
              <input
                required
                value={form.titleEn}
                onChange={(e) => setForm({ ...form, titleEn: e.target.value })}
                className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
              />
            </div>
            <div>
              <label className="block text-xs text-neutral-400 mb-1">Title (Telugu)</label>
              <input
                value={form.titleTe}
                onChange={(e) => setForm({ ...form, titleTe: e.target.value })}
                className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
              />
            </div>
          </div>

          <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
            <div>
              <label className="block text-xs text-neutral-400 mb-1">Description (English)</label>
              <textarea
                rows={2}
                required
                value={form.descEn}
                onChange={(e) => setForm({ ...form, descEn: e.target.value })}
                className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
              />
            </div>
            <div>
              <label className="block text-xs text-neutral-400 mb-1">Description (Telugu)</label>
              <textarea
                rows={2}
                value={form.descTe}
                onChange={(e) => setForm({ ...form, descTe: e.target.value })}
                className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
              />
            </div>
          </div>

          <div className="grid grid-cols-1 md:grid-cols-4 gap-4 items-end">
            <div className="md:col-span-2">
              <label className="block text-xs text-neutral-400 mb-1">Image Path or Cloudinary URL</label>
              <input
                required
                value={form.image}
                onChange={(e) => setForm({ ...form, image: e.target.value })}
                className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
              />
            </div>
            <div>
              <label className="block text-xs text-neutral-400 mb-1">Rating (0-5)</label>
              <input
                type="number"
                step="0.1"
                min="0"
                max="5"
                value={form.rating}
                onChange={(e) => setForm({ ...form, rating: Number(e.target.value) })}
                className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
              />
            </div>
            <div>
              <label className="block text-xs text-neutral-400 mb-1">Sort Order</label>
              <input
                type="number"
                value={form.sortOrder}
                onChange={(e) => setForm({ ...form, sortOrder: Number(e.target.value) })}
                className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
              />
            </div>
          </div>

          <label className="inline-flex items-center gap-2 text-sm text-neutral-200 cursor-pointer">
            <input
              type="checkbox"
              checked={form.stock}
              onChange={(e) => setForm({ ...form, stock: e.target.checked })}
              className="rounded"
            />
            <span>In Stock</span>
          </label>

          <div className="flex justify-end gap-3 pt-2">
            <button
              type="button"
              onClick={() => setShowForm(false)}
              className="px-4 py-2 rounded-xl bg-white/5 text-sm text-neutral-300 hover:bg-white/10"
            >
              Cancel
            </button>
            <button
              type="submit"
              disabled={saving}
              className="inline-flex items-center gap-2 px-4 py-2 rounded-xl bg-emerald-600 hover:bg-emerald-500 text-sm font-semibold text-white cursor-pointer disabled:opacity-50"
            >
              <Check className="w-4 h-4" />
              <span>{saving ? 'Saving...' : 'Save Product'}</span>
            </button>
          </div>
        </form>
      )}

      {loading ? (
        <div className="text-sm text-neutral-400">Loading products...</div>
      ) : items.length === 0 ? (
        <div className="p-8 rounded-2xl bg-[#0b1911] border border-white/10 text-center text-sm text-neutral-400">
          No products in MongoDB yet. Click &quot;Seed Initial Storefront Data&quot; on Overview or add one above.
        </div>
      ) : (
        <div className="overflow-x-auto rounded-2xl border border-emerald-500/15 bg-[#0b1911]">
          <table className="w-full text-left text-sm">
            <thead className="bg-black/25 text-xs uppercase text-neutral-400">
              <tr>
                <th className="px-4 py-3">Product</th>
                <th className="px-4 py-3">Price</th>
                <th className="px-4 py-3">Badge</th>
                <th className="px-4 py-3">Stock</th>
                <th className="px-4 py-3 text-right">Actions</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-white/5">
              {items.map((item) => (
                <tr key={item._id} className="hover:bg-white/[0.02]">
                  <td className="px-4 py-3">
                    <div className="font-semibold text-white">{item.title.en}</div>
                    <div className="text-xs text-neutral-400">{item.slug}</div>
                  </td>
                  <td className="px-4 py-3 text-emerald-300 font-medium">{item.price}</td>
                  <td className="px-4 py-3">
                    <span className="text-[11px] px-2 py-0.5 rounded-full bg-white/5 border border-white/10 text-neutral-300">
                      {item.badge || '—'}
                    </span>
                  </td>
                  <td className="px-4 py-3">
                    <button
                      onClick={() => toggleStock(item)}
                      className={`text-xs px-2.5 py-1 rounded-full font-medium cursor-pointer ${
                        item.stock
                          ? 'bg-emerald-500/15 text-emerald-300 border border-emerald-500/30'
                          : 'bg-red-500/15 text-red-300 border border-red-500/30'
                      }`}
                    >
                      {item.stock ? 'In Stock' : 'Out of Stock'}
                    </button>
                  </td>
                  <td className="px-4 py-3 text-right space-x-2">
                    <button
                      onClick={() => openEdit(item)}
                      className="p-1.5 rounded-lg text-neutral-400 hover:text-white hover:bg-white/5 cursor-pointer"
                      title="Edit"
                    >
                      <Pencil className="w-4 h-4" />
                    </button>
                    <button
                      onClick={() => handleDelete(item._id)}
                      className="p-1.5 rounded-lg text-red-400 hover:bg-red-500/10 cursor-pointer"
                      title="Delete"
                    >
                      <Trash2 className="w-4 h-4" />
                    </button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
    </div>
  );
}
