'use client';

import React, { useEffect, useState, useCallback } from 'react';
import { Plus, Pencil, Trash2, Check, X, Sparkles } from 'lucide-react';

type FestivalTheme = 'sankranti' | 'diwali' | 'ugadi' | 'ganesh' | 'custom';

interface FestivalDoc {
  _id: string;
  title: { en: string; te: string };
  subtitle: { en: string; te: string };
  badgeText: string;
  offerCode: string;
  ctaText: { en: string; te: string };
  theme: FestivalTheme;
  imageUrl: string;
  isActive: boolean;
  sortOrder: number;
}

const EMPTY_FORM = {
  titleEn: '',
  titleTe: '',
  subtitleEn: '',
  subtitleTe: '',
  badgeText: 'FESTIVAL SPECIAL',
  offerCode: '',
  ctaEn: 'Claim Offer on WhatsApp',
  ctaTe: 'వాట్సాప్‌లో ఆఫర్ పొందండి',
  theme: 'sankranti' as FestivalTheme,
  imageUrl: '',
  isActive: true,
  sortOrder: 1,
};

const FESTIVAL_PRESETS = [
  {
    label: '🪁 Sankranti Harvest',
    theme: 'sankranti' as const,
    badgeText: 'SANKRANTI HARVEST OFFER',
    offerCode: 'SANKRANTI15',
    titleEn: 'Makar Sankranti Special — Fresh Farm Coconuts!',
    titleTe: 'సంక్రాంతి శుభాకాంక్షలు — తాజా కొబ్బరి బొండాలపై ప్రత్యేక ఆఫర్!',
    subtitleEn: 'Pre-book bulk tender & mature coconuts for Sankranti celebrations with priority delivery.',
    subtitleTe: 'సంక్రాంతి పండుగ కోసం బల్క్ ఆర్డర్లపై ప్రత్యేక ధరలు మరియు తక్షణ డెలివరీ.',
  },
  {
    label: '🌿 Ugadi Special',
    theme: 'ugadi' as const,
    badgeText: 'UGADI NEW YEAR SPECIAL',
    offerCode: 'UGADI2026',
    titleEn: 'Ugadi Festive Harvest — Direct From Ethakota Orchards',
    titleTe: 'ఉగాది పండుగ ప్రత్యేకం — ఈతకోట తోటల నుండి నేరుగా!',
    subtitleEn: 'Pure organic coconuts & cold-pressed oil packs for auspicious Ugadi rituals.',
    subtitleTe: 'ఉగాది పూజలు మరియు శుభకార్యాల కోసం స్వచ్ఛమైన కొబ్బరికాయలు.',
  },
  {
    label: '🌺 Vinayaka Chavithi',
    theme: 'ganesh' as const,
    badgeText: 'GANESH CHATURTHI SPECIAL',
    offerCode: 'GANESH108',
    titleEn: 'Vinayaka Chavithi Pooja & Bulk Coconut Packs',
    titleTe: 'వినాయక చవితి పూజ & బల్క్ కొబ్బరి ప్యాక్స్',
    subtitleEn: 'Uniform size pooja coconuts available for pandals, temples & home celebrations.',
    subtitleTe: 'మండపాలు, దేవాలయాలు మరియు ఇంటి పూజల కోసం నాణ్యమైన కొబ్బరికాయలు.',
  },
  {
    label: '🪔 Diwali Offer',
    theme: 'diwali' as const,
    badgeText: 'DIWALI FESTIVE DEAL',
    offerCode: 'DIWALI10',
    titleEn: 'Diwali Celebration Offer — Pure Coconut Oil & Gifts',
    titleTe: 'దీపావళి ప్రత్యేక ఆఫర్ — స్వచ్ఛమైన కొబ్బరి నూనె',
    subtitleEn: 'Flat 10% savings on festive cold-pressed coconut oil & bulk orders.',
    subtitleTe: 'దీపావళి సందర్భంగా కోల్డ్ ప్రెస్ కొబ్బరి నూనెపై 10% తగ్గింపు.',
  },
];

export default function AdminFestivalsPage() {
  const [items, setItems] = useState<FestivalDoc[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [showForm, setShowForm] = useState(false);
  const [editingId, setEditingId] = useState<string | null>(null);
  const [form, setForm] = useState(EMPTY_FORM);
  const [saving, setSaving] = useState(false);

  const load = useCallback(async (signal?: AbortSignal) => {
    try {
      const res = await fetch('/api/admin/festivals', { signal });
      const data = await res.json();
      if (!res.ok) throw new Error(data.error || 'Failed to load festival banners');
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

  const openEdit = (item: FestivalDoc) => {
    setEditingId(item._id);
    setForm({
      titleEn: item.title.en,
      titleTe: item.title.te || '',
      subtitleEn: item.subtitle?.en || '',
      subtitleTe: item.subtitle?.te || '',
      badgeText: item.badgeText || 'FESTIVAL SPECIAL',
      offerCode: item.offerCode || '',
      ctaEn: item.ctaText?.en || 'Claim Offer on WhatsApp',
      ctaTe: item.ctaText?.te || 'వాట్సాప్‌లో ఆఫర్ పొందండి',
      theme: item.theme || 'sankranti',
      imageUrl: item.imageUrl || '',
      isActive: item.isActive,
      sortOrder: item.sortOrder || 0,
    });
    setShowForm(true);
  };

  const applyPreset = (p: (typeof FESTIVAL_PRESETS)[number]) => {
    setForm((prev) => ({
      ...prev,
      theme: p.theme,
      badgeText: p.badgeText,
      offerCode: p.offerCode,
      titleEn: p.titleEn,
      titleTe: p.titleTe,
      subtitleEn: p.subtitleEn,
      subtitleTe: p.subtitleTe,
    }));
  };

  const handleSave = async (e: React.FormEvent) => {
    e.preventDefault();
    setSaving(true);
    setError('');
    const payload = {
      title: { en: form.titleEn.trim(), te: form.titleTe.trim() },
      subtitle: { en: form.subtitleEn.trim(), te: form.subtitleTe.trim() },
      badgeText: form.badgeText.trim(),
      offerCode: form.offerCode.trim().toUpperCase(),
      ctaText: { en: form.ctaEn.trim(), te: form.ctaTe.trim() },
      theme: form.theme,
      imageUrl: form.imageUrl.trim(),
      isActive: form.isActive,
      sortOrder: Number(form.sortOrder),
    };

    try {
      const url = editingId ? `/api/admin/festivals/${editingId}` : '/api/admin/festivals';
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

  const toggleActive = async (item: FestivalDoc) => {
    await fetch(`/api/admin/festivals/${item._id}`, {
      method: 'PATCH',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ isActive: !item.isActive }),
    });
    await load();
  };

  const handleDelete = async (id: string) => {
    if (!confirm('Delete this festival banner?')) return;
    await fetch(`/api/admin/festivals/${id}`, { method: 'DELETE' });
    await load();
  };

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl font-bold text-white flex items-center gap-2">
            <Sparkles className="w-6 h-6 text-amber-400" />
            <span>Festivals &amp; Home Banners</span>
          </h1>
          <p className="text-sm text-neutral-400 mt-1">
            Publish animated festival offers &amp; promo banners directly on the home screen.
          </p>
        </div>
        <button
          onClick={openCreate}
          className="inline-flex items-center gap-2 px-4 py-2.5 rounded-xl bg-emerald-600 hover:bg-emerald-500 text-white text-sm font-semibold cursor-pointer"
        >
          <Plus className="w-4 h-4" />
          <span>Add Festival Banner</span>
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
          className="p-6 rounded-2xl bg-[#0b1911] border border-emerald-500/25 space-y-5"
        >
          <div className="flex items-center justify-between">
            <h2 className="text-lg font-semibold text-white">
              {editingId ? 'Edit Festival Banner' : 'New Festival Banner'}
            </h2>
            <button
              type="button"
              onClick={() => setShowForm(false)}
              className="p-1.5 text-neutral-400 hover:text-white"
            >
              <X className="w-5 h-5" />
            </button>
          </div>

          <div className="flex flex-wrap items-center gap-2">
            <span className="text-xs text-neutral-400 mr-1">Quick Festival Presets:</span>
            {FESTIVAL_PRESETS.map((p) => (
              <button
                key={p.label}
                type="button"
                onClick={() => applyPreset(p)}
                className="text-xs px-3 py-1.5 rounded-xl bg-white/5 hover:bg-white/10 text-neutral-200 border border-white/10 cursor-pointer"
              >
                {p.label}
              </button>
            ))}
          </div>

          <div className="grid grid-cols-1 md:grid-cols-4 gap-4">
            <div>
              <label className="block text-xs text-neutral-400 mb-1">Theme Style</label>
              <select
                value={form.theme}
                onChange={(e) => setForm({ ...form, theme: e.target.value as FestivalTheme })}
                className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
              >
                <option value="sankranti">Sankranti (Gold &amp; Emerald)</option>
                <option value="ugadi">Ugadi (Fresh Lime &amp; Green)</option>
                <option value="ganesh">Ganesh Chavithi (Saffron &amp; Rose)</option>
                <option value="diwali">Diwali (Royal Purple &amp; Gold)</option>
                <option value="custom">KSR Classic Emerald</option>
              </select>
            </div>
            <div>
              <label className="block text-xs text-neutral-400 mb-1">Badge Text</label>
              <input
                value={form.badgeText}
                onChange={(e) => setForm({ ...form, badgeText: e.target.value })}
                className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
              />
            </div>
            <div>
              <label className="block text-xs text-neutral-400 mb-1">Offer Code (Optional)</label>
              <input
                value={form.offerCode}
                onChange={(e) => setForm({ ...form, offerCode: e.target.value })}
                placeholder="SANKRANTI15"
                className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
              />
            </div>
            <div>
              <label className="block text-xs text-neutral-400 mb-1">Banner Image URL (Optional)</label>
              <input
                value={form.imageUrl}
                onChange={(e) => setForm({ ...form, imageUrl: e.target.value })}
                placeholder="https://res.cloudinary.com/..."
                className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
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
            <div>
              <label className="block text-xs text-neutral-400 mb-1">Subtitle (English)</label>
              <textarea
                rows={2}
                value={form.subtitleEn}
                onChange={(e) => setForm({ ...form, subtitleEn: e.target.value })}
                className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
              />
            </div>
            <div>
              <label className="block text-xs text-neutral-400 mb-1">Subtitle (Telugu)</label>
              <textarea
                rows={2}
                value={form.subtitleTe}
                onChange={(e) => setForm({ ...form, subtitleTe: e.target.value })}
                className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
              />
            </div>
          </div>

          <label className="inline-flex items-center gap-2 text-sm text-neutral-200 cursor-pointer">
            <input
              type="checkbox"
              checked={form.isActive}
              onChange={(e) => setForm({ ...form, isActive: e.target.checked })}
            />
            <span>Active on Home Screen</span>
          </label>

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
              <span>{saving ? 'Saving...' : 'Save Banner'}</span>
            </button>
          </div>
        </form>
      )}

      {loading ? (
        <div className="text-sm text-neutral-400">Loading festival banners...</div>
      ) : items.length === 0 ? (
        <div className="p-8 rounded-2xl bg-[#0b1911] border border-white/10 text-center text-sm text-neutral-400">
          No festival banners yet. Click &quot;Add Festival Banner&quot; and pick a preset!
        </div>
      ) : (
        <div className="space-y-3">
          {items.map((item) => (
            <div
              key={item._id}
              className="p-5 rounded-2xl bg-[#0b1911] border border-emerald-500/15 flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4"
            >
              <div>
                <div className="flex flex-wrap items-center gap-2">
                  <span className="font-semibold text-white">{item.title.en}</span>
                  <span className="text-[11px] uppercase px-2 py-0.5 rounded-full bg-white/5 text-amber-300 border border-amber-500/20">
                    {item.theme}
                  </span>
                  {item.offerCode && (
                    <span className="text-[11px] font-mono px-2 py-0.5 rounded-full bg-emerald-500/15 text-emerald-300">
                      {item.offerCode}
                    </span>
                  )}
                </div>
                <p className="text-xs text-neutral-400 mt-1">{item.subtitle?.en}</p>
              </div>

              <div className="flex items-center gap-2">
                <button
                  onClick={() => toggleActive(item)}
                  className={`text-xs px-3 py-1.5 rounded-full font-medium cursor-pointer ${
                    item.isActive
                      ? 'bg-emerald-500/15 text-emerald-300 border border-emerald-500/30'
                      : 'bg-neutral-500/15 text-neutral-400 border border-white/10'
                  }`}
                >
                  {item.isActive ? 'Live' : 'Hidden'}
                </button>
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
          ))}
        </div>
      )}
    </div>
  );
}
