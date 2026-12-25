'use client';

import React, { useEffect, useState, useCallback } from 'react';
import { Plus, Pencil, Trash2, Check, X, Upload } from 'lucide-react';

interface ProductVariantDoc {
  label: string;
  weight: string;
  retailPrice: number;
  wholesalePrice: number;
  stockQty: number;
}

interface ProductDoc {
  _id: string;
  slug: string;
  title: { en: string; te: string };
  desc: { en: string; te: string };
  category?: string;
  price: string;
  rating: number;
  stock: boolean;
  stockQty?: number;
  isFeatured?: boolean;
  image: string;
  images?: string[];
  variants?: ProductVariantDoc[];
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
  category: 'Coconuts',
  price: '₹35 / piece',
  rating: 4.9,
  stock: true,
  stockQty: 100,
  isFeatured: false,
  image: '/products/tender/tender.jpg',
  imagesText: '',
  variantsText: '',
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

  const load = useCallback(async (signal?: AbortSignal) => {
    try {
      const res = await fetch('/api/admin/products', { signal });
      const data = await res.json();
      if (!res.ok) throw new Error(data.error || 'Failed to load products');
      setItems(data.items || []);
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
      category: item.category || 'Coconuts',
      price: item.price,
      rating: item.rating,
      stock: item.stock,
      stockQty: item.stockQty ?? 100,
      isFeatured: Boolean(item.isFeatured),
      image: item.image,
      imagesText: (item.images || []).join(', '),
      variantsText: (item.variants || [])
        .map((v) => `${v.label} | ${v.weight} | ${v.retailPrice} | ${v.wholesalePrice} | ${v.stockQty}`)
        .join('\n'),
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
    const images = form.imagesText
      .split(/[,\n]/)
      .map((s) => s.trim())
      .filter(Boolean);
    const variants = form.variantsText
      .split('\n')
      .map((line) => line.trim())
      .filter(Boolean)
      .map((line) => {
        const [label = '', weight = '', rp = '0', wp = '0', sq = '0'] = line
          .split('|')
          .map((p) => p.trim());
        return {
          label,
          weight,
          retailPrice: Number(rp) || 0,
          wholesalePrice: Number(wp) || 0,
          stockQty: Number(sq) || 0,
        };
      })
      .filter((v) => v.label.length > 0);

    const payload = {
      slug: form.slug.trim(),
      title: { en: form.titleEn.trim(), te: form.titleTe.trim() },
      desc: { en: form.descEn.trim(), te: form.descTe.trim() },
      category: form.category.trim() || 'Coconuts',
      price: form.price.trim(),
      rating: Number(form.rating),
      stock: form.stock,
      stockQty: Number(form.stockQty),
      isFeatured: form.isFeatured,
      image: form.image.trim(),
      images,
      variants,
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
      if (data.item) {
        setItems((prev) =>
          editingId
            ? prev.map((p) => (p._id === editingId ? data.item : p))
            : [...prev, data.item]
        );
      } else {
        await load();
      }
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Save failed');
    } finally {
      setSaving(false);
    }
  };

  const toggleStock = async (item: ProductDoc) => {
    const nextStock = !item.stock;
    setItems((prev) => prev.map((p) => (p._id === item._id ? { ...p, stock: nextStock } : p)));
    try {
      const res = await fetch(`/api/admin/products/${item._id}`, {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ stock: nextStock }),
      });
      if (!res.ok) {
        const data = await res.json().catch(() => ({}));
        throw new Error(data.error || 'Failed to update stock');
      }
    } catch (err) {
      setItems((prev) => prev.map((p) => (p._id === item._id ? { ...p, stock: item.stock } : p)));
      setError(err instanceof Error ? err.message : 'Failed to update stock');
    }
  };

  const handleDelete = async (id: string) => {
    if (!confirm('Delete this product?')) return;
    try {
      const res = await fetch(`/api/admin/products/${id}`, { method: 'DELETE' });
      if (!res.ok) throw new Error('Delete failed');
      setItems((prev) => prev.filter((p) => p._id !== id));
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

          <div className="grid grid-cols-1 md:grid-cols-3 gap-4 items-center">
            <div>
              <label className="block text-xs text-neutral-400 mb-1">Category</label>
              <input
                value={form.category}
                onChange={(e) => setForm({ ...form, category: e.target.value })}
                className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
                placeholder="Coconuts / Oils / Copra"
              />
            </div>
            <div>
              <label className="block text-xs text-neutral-400 mb-1">Stock Quantity</label>
              <input
                type="number"
                min={0}
                value={form.stockQty}
                onChange={(e) => setForm({ ...form, stockQty: Number(e.target.value) })}
                className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
              />
            </div>
            <label className="inline-flex items-center gap-2 text-xs text-amber-300 pt-4 cursor-pointer">
              <input
                type="checkbox"
                checked={form.isFeatured}
                onChange={(e) => setForm({ ...form, isFeatured: e.target.checked })}
              />
              Featured Product (highlight on storefront)
            </label>
          </div>

          <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
            <div>
              <label className="block text-xs text-neutral-400 mb-1">Additional Image URLs (comma separated)</label>
              <input
                value={form.imagesText}
                onChange={(e) => setForm({ ...form, imagesText: e.target.value })}
                className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
                placeholder="/products/tender/2.jpg, https://res.cloudinary.com/..."
              />
            </div>
            <div>
              <label className="block text-xs text-neutral-400 mb-1">Variants (one per line: Label | Weight | Retail | Wholesale | Qty)</label>
              <textarea
                rows={2}
                value={form.variantsText}
                onChange={(e) => setForm({ ...form, variantsText: e.target.value })}
                className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-xs text-white"
                placeholder="Small | 300ml | 30 | 25 | 50"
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
              <label className="block text-xs text-neutral-400 mb-1">Image Path, URL, or Upload from Device (Saved in MongoDB)</label>
              <div className="flex items-center gap-2">
                <input
                  required
                  value={form.image}
                  onChange={(e) => setForm({ ...form, image: e.target.value })}
                  className="flex-1 px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
                  placeholder="https://... or upload an image"
                />
                <label className="inline-flex items-center gap-1.5 px-3 py-2 rounded-xl bg-emerald-600/20 hover:bg-emerald-600/30 border border-emerald-500/30 text-emerald-300 text-xs font-semibold cursor-pointer shrink-0 transition-colors">
                  <Upload className="w-3.5 h-3.5" />
                  <span>Upload</span>
                  <input
                    type="file"
                    accept="image/*"
                    className="hidden"
                    onChange={(e) => {
                      const file = e.target.files?.[0];
                      if (!file) return;
                      const reader = new FileReader();
                      reader.onload = () => {
                        if (typeof reader.result !== 'string') return;
                        const img = new window.Image();
                        img.onload = () => {
                          const maxDim = 1200;
                          const scale = Math.min(1, maxDim / Math.max(img.width, img.height));
                          const canvas = document.createElement('canvas');
                          canvas.width = Math.round(img.width * scale);
                          canvas.height = Math.round(img.height * scale);
                          const ctx = canvas.getContext('2d');
                          if (ctx) {
                            ctx.drawImage(img, 0, 0, canvas.width, canvas.height);
                            setForm((prev) => ({ ...prev, image: canvas.toDataURL('image/jpeg', 0.82) }));
                          } else {
                            setForm((prev) => ({ ...prev, image: reader.result as string }));
                          }
                        };
                        img.src = reader.result;
                      };
                      reader.readAsDataURL(file);
                    }}
                  />
                </label>
              </div>
              {form.image && (
                <div className="mt-2 flex items-center gap-2">
                  <img
                    src={form.image}
                    alt="Product Preview"
                    className="w-12 h-12 rounded-lg object-cover border border-white/10 bg-black/40"
                  />
                  <span className="text-[11px] text-neutral-400">
                    {form.image.startsWith('data:image/') ? 'Uploaded image ready to save to MongoDB' : 'External / static image path'}
                  </span>
                </div>
              )}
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
