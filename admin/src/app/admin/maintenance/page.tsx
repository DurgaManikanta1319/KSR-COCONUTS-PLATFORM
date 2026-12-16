'use client';

import React, { useEffect, useState, useCallback } from 'react';
import { Wrench, Power, Check, Sparkles, ExternalLink } from 'lucide-react';
import Link from 'next/link';

interface MaintenanceState {
  enabled: boolean;
  mode: 'fullpage' | 'banner' | 'modal';
  allowDismiss: boolean;
  titleEn: string;
  titleTe: string;
  messageEn: string;
  messageTe: string;
  etaText: string;
}

interface FullSettings {
  launchCountdown: { enabled: boolean; targetDate: string };
  announcementModal: Record<string, unknown>;
  whatsapp: { phoneNumber: string; defaultGreeting: string };
  maintenanceBanner: MaintenanceState;
}

const DEFAULT_MAINTENANCE: MaintenanceState = {
  enabled: false,
  mode: 'fullpage',
  allowDismiss: false,
  titleEn: 'Website Under Maintenance',
  titleTe: 'వెబ్‌సైట్ నిర్వహణలో ఉంది',
  messageEn:
    'We are updating our harvest catalog. For urgent orders, reach us directly on WhatsApp.',
  messageTe:
    'మేము మా వెబ్‌సైట్‌ను అప్‌డేట్ చేస్తున్నాము. అత్యవసర ఆర్డర్ల కోసం వాట్సాప్‌లో సంప్రదించండి.',
  etaText: 'Back shortly',
};

const PRESETS = [
  {
    label: 'Full Site Under Maintenance',
    mode: 'fullpage' as const,
    etaText: 'Back in 30 mins',
    titleEn: 'Website Under Maintenance',
    titleTe: 'వెబ్‌సైట్ నిర్వహణలో ఉంది',
    messageEn:
      'We are performing scheduled upgrades to serve you better. For urgent coconut orders, contact us on WhatsApp or call directly.',
    messageTe:
      'మెరుగైన సేవల కోసం వెబ్‌సైట్ నిర్వహణ జరుగుతోంది. అత్యవసర ఆర్డర్ల కోసం వాట్సాప్ లేదా కాల్ ద్వారా సంప్రదించండి.',
  },
  {
    label: 'Price / Stock Update Banner',
    mode: 'banner' as const,
    etaText: 'Updating prices',
    titleEn: 'Catalog Update in Progress',
    titleTe: 'ధరల అప్‌డేట్ జరుగుతోంది',
    messageEn:
      'Today’s fresh harvest prices are being updated. Please confirm rates on WhatsApp before bulk ordering.',
    messageTe:
      'నేటి తాజా పంట ధరలు అప్‌డేట్ చేయబడుతున్నాయి. హోల్‌సేల్ ఆర్డర్లకు వాట్సాప్‌లో సంప్రదించండి.',
  },
];

export default function AdminMaintenancePage() {
  const [fullSettings, setFullSettings] = useState<FullSettings | null>(null);
  const [form, setForm] = useState<MaintenanceState>(DEFAULT_MAINTENANCE);
  const [loading, setLoading] = useState(true);
  const [toggling, setToggling] = useState(false);
  const [saving, setSaving] = useState(false);
  const [statusMsg, setStatusMsg] = useState('');
  const [error, setError] = useState('');

  const load = useCallback(async (signal?: AbortSignal) => {
    try {
      const res = await fetch('/api/admin/settings', { signal });
      const data = await res.json();
      if (!res.ok) throw new Error(data.error || 'Failed to load settings');
      const s = data.settings;
      setFullSettings(s);
      setForm({ ...DEFAULT_MAINTENANCE, ...(s?.maintenanceBanner || {}) });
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

  const persistMaintenance = async (nextState: MaintenanceState, msg: string) => {
    if (!fullSettings) return;
    setError('');
    setStatusMsg('');
    const res = await fetch('/api/admin/settings', {
      method: 'PUT',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        ...fullSettings,
        maintenanceBanner: nextState,
      }),
    });
    const data = await res.json();
    if (!res.ok) throw new Error(data.error || 'Failed to update maintenance state');
    setFullSettings(data.settings);
    setForm({ ...DEFAULT_MAINTENANCE, ...(data.settings?.maintenanceBanner || nextState) });
    setStatusMsg(msg);
  };

  const handleInstantToggle = async () => {
    setToggling(true);
    try {
      const next: MaintenanceState = { ...form, enabled: !form.enabled };
      await persistMaintenance(
        next,
        next.enabled
          ? 'Maintenance mode is now LIVE on the storefront.'
          : 'Maintenance mode turned OFF. Storefront is live.'
      );
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Toggle failed');
    } finally {
      setToggling(false);
    }
  };

  const handleSaveDetails = async (e: React.FormEvent) => {
    e.preventDefault();
    setSaving(true);
    try {
      await persistMaintenance(form, 'Maintenance settings saved.');
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Save failed');
    } finally {
      setSaving(false);
    }
  };

  const applyPreset = (preset: (typeof PRESETS)[number]) => {
    setForm((prev) => ({
      ...prev,
      mode: preset.mode,
      etaText: preset.etaText,
      titleEn: preset.titleEn,
      titleTe: preset.titleTe,
      messageEn: preset.messageEn,
      messageTe: preset.messageTe,
    }));
  };

  if (loading) {
    return <div className="text-sm text-neutral-400">Loading maintenance module...</div>;
  }

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
        <div>
          <h1 className="text-2xl font-bold text-white flex items-center gap-2.5">
            <Wrench className="w-6 h-6 text-amber-400" />
            <span>Instant Maintenance Mode</span>
          </h1>
          <p className="text-sm text-neutral-400 mt-1">
            Put your public website under maintenance instantly with one click. Admin panel stays
            accessible.
          </p>
        </div>

        <Link
          href="/"
          target="_blank"
          className="inline-flex items-center gap-2 px-4 py-2 rounded-xl bg-white/5 hover:bg-white/10 text-xs font-semibold text-neutral-200 border border-white/10 w-fit"
        >
          <span>Preview Storefront</span>
          <ExternalLink className="w-3.5 h-3.5" />
        </Link>
      </div>

      {error && (
        <div className="p-3.5 rounded-xl bg-red-500/10 border border-red-500/30 text-red-300 text-sm">
          {error}
        </div>
      )}
      {statusMsg && (
        <div className="p-3.5 rounded-xl bg-emerald-500/10 border border-emerald-500/30 text-emerald-300 text-sm">
          {statusMsg}
        </div>
      )}

      {/* Instant 1-Click Switch Card */}
      <div
        className={`p-6 rounded-2xl border transition-colors flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4 ${
          form.enabled
            ? 'bg-amber-950/30 border-amber-500/40'
            : 'bg-[#0b1911] border-emerald-500/20'
        }`}
      >
        <div>
          <div className="flex items-center gap-2.5">
            <span
              className={`w-2.5 h-2.5 rounded-full ${
                form.enabled ? 'bg-amber-400 animate-pulse' : 'bg-emerald-400'
              }`}
            />
            <span className="text-lg font-bold text-white">
              {form.enabled ? 'Website is UNDER MAINTENANCE' : 'Website is LIVE'}
            </span>
          </div>
          <p className="text-sm text-neutral-400 mt-1">
            {form.enabled
              ? `Currently showing "${form.mode}" maintenance screen to visitors.`
              : 'Visitors see the normal storefront.'}
          </p>
        </div>

        <button
          onClick={handleInstantToggle}
          disabled={toggling}
          className={`inline-flex items-center justify-center gap-2.5 px-6 py-3 rounded-xl font-bold text-sm transition-colors cursor-pointer disabled:opacity-50 ${
            form.enabled
              ? 'bg-emerald-600 hover:bg-emerald-500 text-white'
              : 'bg-amber-500 hover:bg-amber-400 text-black'
          }`}
        >
          <Power className="w-4 h-4" />
          <span>
            {toggling
              ? 'Updating...'
              : form.enabled
              ? 'Turn OFF Maintenance (Go Live)'
              : 'Turn ON Maintenance Now'}
          </span>
        </button>
      </div>

      {/* Quick Presets */}
      <div className="flex flex-wrap items-center gap-2">
        <span className="text-xs font-semibold text-neutral-400 flex items-center gap-1 mr-1">
          <Sparkles className="w-3.5 h-3.5 text-amber-400" /> Quick Presets:
        </span>
        {PRESETS.map((p) => (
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

      {/* Customization Form */}
      <form
        onSubmit={handleSaveDetails}
        className="p-6 rounded-2xl bg-[#0b1911] border border-emerald-500/15 space-y-5"
      >
        <h2 className="text-base font-semibold text-white">Customize Maintenance Screen</h2>

        <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
          <div>
            <label className="block text-xs text-neutral-400 mb-1">Display Mode</label>
            <select
              value={form.mode}
              onChange={(e) =>
                setForm({ ...form, mode: e.target.value as MaintenanceState['mode'] })
              }
              className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
            >
              <option value="fullpage">Full Website Under Maintenance (Blocks Site)</option>
              <option value="modal">Center Popup Modal</option>
              <option value="banner">Top Announcement Banner</option>
            </select>
          </div>

          <div>
            <label className="block text-xs text-neutral-400 mb-1">ETA / Status Badge</label>
            <input
              value={form.etaText}
              onChange={(e) => setForm({ ...form, etaText: e.target.value })}
              placeholder="Back shortly"
              className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
            />
          </div>

          <div className="flex items-end pb-2">
            <label className="inline-flex items-center gap-2 text-sm text-neutral-200 cursor-pointer">
              <input
                type="checkbox"
                checked={form.allowDismiss}
                onChange={(e) => setForm({ ...form, allowDismiss: e.target.checked })}
              />
              <span>Allow Dismiss (Banner/Modal only)</span>
            </label>
          </div>
        </div>

        <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
          <div>
            <label className="block text-xs text-neutral-400 mb-1">Title (English)</label>
            <input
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
            <label className="block text-xs text-neutral-400 mb-1">Message (English)</label>
            <textarea
              rows={3}
              value={form.messageEn}
              onChange={(e) => setForm({ ...form, messageEn: e.target.value })}
              className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
            />
          </div>
          <div>
            <label className="block text-xs text-neutral-400 mb-1">Message (Telugu)</label>
            <textarea
              rows={3}
              value={form.messageTe}
              onChange={(e) => setForm({ ...form, messageTe: e.target.value })}
              className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
            />
          </div>
        </div>

        <button
          type="submit"
          disabled={saving}
          className="inline-flex items-center gap-2 px-5 py-2.5 rounded-xl bg-emerald-600 hover:bg-emerald-500 text-sm font-semibold text-white cursor-pointer disabled:opacity-50"
        >
          <Check className="w-4 h-4" />
          <span>{saving ? 'Saving...' : 'Save Maintenance Settings'}</span>
        </button>
      </form>
    </div>
  );
}
