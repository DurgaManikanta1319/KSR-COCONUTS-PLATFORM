'use client';

import React, { useEffect, useState, useCallback } from 'react';
import Image from 'next/image';
import { Plus, Pencil, Trash2, Check, X, Upload, CloudUpload } from 'lucide-react';

interface GalleryDoc {
  _id: string;
  title: { en: string; te: string };
  description: { en: string; te: string };
  category: 'harvesting' | 'packing' | 'loading' | 'events';
  src: string;
  aspect: string;
  isActive: boolean;
  sortOrder: number;
}

const EMPTY_GALLERY = {
  titleEn: '',
  titleTe: '',
  descEn: '',
  descTe: '',
  category: 'harvesting' as GalleryDoc['category'],
  src: '/gallery/gallery1.jpg',
  aspect: 'aspect-[3/4]',
  isActive: true,
  sortOrder: 0,
};

export default function AdminGalleryPage() {
  const [items, setItems] = useState<GalleryDoc[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [showForm, setShowForm] = useState(false);
  const [editingId, setEditingId] = useState<string | null>(null);
  const [form, setForm] = useState(EMPTY_GALLERY);
  const [saving, setSaving] = useState(false);
  const [migrating, setMigrating] = useState(false);
  const [migrateMsg, setMigrateMsg] = useState('');

  const handleMigrateCloudinary = async () => {
    setMigrating(true);
    setMigrateMsg('');
    setError('');
    try {
      const res = await fetch('/api/admin/migrate-cloudinary', { method: 'POST' });
      const data = await res.json();
      if (!res.ok) throw new Error(data.error || 'Migration failed');
      setMigrateMsg(
        `Migrated to Cloudinary — Products: ${data.migratedProducts}, Gallery: ${data.migratedGallery}, Banners: ${data.migratedBanners}, Hero: ${data.migratedHero ? 'Yes' : 'No'}`
      );
      await load();
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Migration failed');
    } finally {
      setMigrating(false);
    }
  };

  const load = useCallback(async (signal?: AbortSignal) => {
    try {
      const res = await fetch('/api/admin/gallery', { signal });
      const data = await res.json();
      if (!res.ok) throw new Error(data.error || 'Failed to load gallery');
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
    setForm({ ...EMPTY_GALLERY, sortOrder: items.length + 1 });
    setShowForm(true);
  };

  const openEdit = (item: GalleryDoc) => {
    setEditingId(item._id);
    setForm({
      titleEn: item.title.en,
      titleTe: item.title.te || '',
      descEn: item.description?.en || '',
      descTe: item.description?.te || '',
      category: item.category,
      src: item.src,
      aspect: item.aspect || 'aspect-[3/4]',
      isActive: item.isActive,
      sortOrder: item.sortOrder,
    });
    setShowForm(true);
  };

  const handleSave = async (e: React.FormEvent) => {
    e.preventDefault();
    setSaving(true);
    setError('');
    const payload = {
      title: { en: form.titleEn.trim(), te: form.titleTe.trim() },
      description: { en: form.descEn.trim(), te: form.descTe.trim() },
      category: form.category,
      src: form.src.trim(),
      aspect: form.aspect,
      isActive: form.isActive,
      sortOrder: Number(form.sortOrder),
    };

    try {
      const url = editingId ? `/api/admin/gallery/${editingId}` : '/api/admin/gallery';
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
            ? prev.map((g) => (g._id === editingId ? data.item : g))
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

  const handleDelete = async (id: string) => {
    if (!confirm('Delete this gallery item?')) return;
    try {
      const res = await fetch(`/api/admin/gallery/${id}`, { method: 'DELETE' });
      if (!res.ok) throw new Error('Delete failed');
      setItems((prev) => prev.filter((g) => g._id !== id));
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Delete failed');
    }
  };

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl font-bold text-white">Gallery</h1>
          <p className="text-sm text-neutral-400 mt-1">
            Manage farm &amp; dispatch photos using local paths or Cloudinary URLs.
          </p>
        </div>
        <div className="flex flex-wrap items-center gap-2">
          <button
            onClick={() => void handleMigrateCloudinary()}
            disabled={migrating}
            className="inline-flex items-center gap-2 px-4 py-2.5 rounded-xl bg-sky-600 hover:bg-sky-500 disabled:opacity-50 text-white text-sm font-semibold cursor-pointer"
          >
            <CloudUpload className="w-4 h-4" />
            <span>{migrating ? 'Migrating...' : 'Migrate to Cloudinary'}</span>
          </button>
          <button
            onClick={openCreate}
            className="inline-flex items-center gap-2 px-4 py-2.5 rounded-xl bg-emerald-600 hover:bg-emerald-500 text-white text-sm font-semibold cursor-pointer"
          >
            <Plus className="w-4 h-4" />
            <span>Add Photo</span>
          </button>
        </div>
      </div>

      {migrateMsg && (
        <div className="p-3.5 rounded-xl bg-emerald-500/10 border border-emerald-500/30 text-emerald-300 text-sm">
          {migrateMsg}
        </div>
      )}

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
              {editingId ? 'Edit Gallery Item' : 'New Gallery Item'}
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
              <label className="block text-xs text-neutral-400 mb-1">Category</label>
              <select
                value={form.category}
                onChange={(e) =>
                  setForm({ ...form, category: e.target.value as GalleryDoc['category'] })
                }
                className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
              >
                <option value="harvesting">Harvesting</option>
                <option value="packing">Packing</option>
                <option value="loading">Loading</option>
                <option value="events">Events</option>
              </select>
            </div>
            <div>
              <label className="block text-xs text-neutral-400 mb-1">Aspect Ratio</label>
              <select
                value={form.aspect}
                onChange={(e) => setForm({ ...form, aspect: e.target.value })}
                className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
              >
                <option value="aspect-[2/3]">Portrait (2:3)</option>
                <option value="aspect-[3/4]">Portrait (3:4)</option>
                <option value="aspect-[5/4]">Landscape (5:4)</option>
                <option value="aspect-[3/2]">Landscape (3:2)</option>
                <option value="aspect-[16/9]">Wide (16:9)</option>
              </select>
            </div>
            <div>
              <label className="block text-xs text-neutral-400 mb-1">Image URL / Upload from Device (Saved in MongoDB)</label>
              <div className="flex items-center gap-2">
                <input
                  required
                  value={form.src}
                  onChange={(e) => setForm({ ...form, src: e.target.value })}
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
                            setForm((prev) => ({ ...prev, src: canvas.toDataURL('image/jpeg', 0.82) }));
                          } else {
                            setForm((prev) => ({ ...prev, src: reader.result as string }));
                          }
                        };
                        img.src = reader.result;
                      };
                      reader.readAsDataURL(file);
                    }}
                  />
                </label>
              </div>
              {form.src && (
                <div className="mt-2 flex items-center gap-2">
                  <img
                    src={form.src}
                    alt="Preview"
                    className="w-14 h-14 rounded-lg object-cover border border-white/10 bg-black/40"
                  />
                  <span className="text-[11px] text-neutral-400">
                    {form.src.startsWith('data:image/') ? 'Uploaded image ready to save to MongoDB' : 'External / static image path'}
                  </span>
                </div>
              )}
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
              <span>{saving ? 'Saving...' : 'Save Photo'}</span>
            </button>
          </div>
        </form>
      )}

      {loading ? (
        <div className="text-sm text-neutral-400">Loading gallery...</div>
      ) : (
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4">
          {items.map((item) => (
            <div
              key={item._id}
              className="rounded-2xl overflow-hidden bg-[#0b1911] border border-emerald-500/15 flex flex-col"
            >
              <div className="h-44 bg-black/40 overflow-hidden relative">
                <Image
                  src={item.src}
                  alt={item.title.en}
                  fill
                  sizes="(max-width: 640px) 100vw, (max-width: 1024px) 50vw, 33vw"
                  unoptimized={
                    item.src.startsWith('http') && !item.src.includes('res.cloudinary.com')
                  }
                  className="object-cover"
                />
                <span className="absolute top-2.5 left-2.5 text-[10px] uppercase font-bold px-2.5 py-1 rounded-full bg-black/70 text-emerald-300 border border-emerald-500/30">
                  {item.category}
                </span>
              </div>
              <div className="p-4 flex-1 flex flex-col justify-between gap-3">
                <div>
                  <div className="font-semibold text-white text-sm">{item.title.en}</div>
                  <div className="text-xs text-neutral-400 mt-1 line-clamp-2">
                    {item.description?.en}
                  </div>
                </div>
                <div className="flex items-center justify-end gap-2 pt-2 border-t border-white/5">
                  <button
                    onClick={() => openEdit(item)}
                    className="p-1.5 rounded-lg text-neutral-400 hover:text-white hover:bg-white/5 cursor-pointer"
                  >
                    <Pencil className="w-4 h-4" />
                  </button>
                  <button
                    onClick={() => handleDelete(item._id)}
                    className="p-1.5 rounded-lg text-red-400 hover:bg-red-500/10 cursor-pointer"
                  >
                    <Trash2 className="w-4 h-4" />
                  </button>
                </div>
              </div>
            </div>
          ))}
        </div>
      )}
    </div>
  );
}
