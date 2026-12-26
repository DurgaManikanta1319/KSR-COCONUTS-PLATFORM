'use client';

import React, { useEffect, useState, useCallback } from 'react';
import { Wrench, Power, Check, Sparkles, ExternalLink, Sunrise, Moon, Timer, Snowflake } from 'lucide-react';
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

interface ScheduledBannerState {
  enabled: boolean;
  startTime: string;
  endTime: string;
  allowDismiss: boolean;
  titleEn: string;
  titleTe: string;
  messageEn: string;
  messageTe: string;
}

interface LaunchCountdownState {
  enabled: boolean;
  targetDate: string;
  headlineEn: string;
  subtextEn: string;
  allowDismiss: boolean;
}

type SeasonalThemeKey = 'default' | 'winter' | 'christmas' | 'new_year' | 'pongal' | 'auto';

interface FullSettings {
  launchCountdown: LaunchCountdownState;
  announcementModal: Record<string, unknown>;
  whatsapp: { phoneNumber: string; defaultGreeting: string };
  maintenanceBanner: MaintenanceState;
  morningBanner?: ScheduledBannerState;
  nightBanner?: ScheduledBannerState;
  appTheme?: { activeTheme: SeasonalThemeKey };
  purlyEditPopup?: { enabled: boolean };
}

const SEASONAL_THEMES: Array<{
  key: SeasonalThemeKey;
  label: string;
  desc: string;
  badge: string;
}> = [
  { key: 'default', label: 'Default Tropical', desc: 'Classic coconut forest & terracotta', badge: '🌴' },
  { key: 'winter', label: 'Winter Frost', desc: 'Icy pine blue & falling snowflakes', badge: '❄️' },
  { key: 'christmas', label: 'Christmas', desc: 'Holly green, crimson & snow', badge: '🎄' },
  { key: 'new_year', label: 'New Year', desc: 'Midnight royal & golden sparkles', badge: '🎆' },
  { key: 'pongal', label: 'Pongal / Sankranti', desc: 'Sugarcane green, turmeric & confetti', badge: '🌾' },
  { key: 'auto', label: 'Auto by Calendar', desc: 'Switches automatically by festival dates', badge: '📅' },
];

const DEFAULT_COUNTDOWN: LaunchCountdownState = {
  enabled: false,
  targetDate: '2026-12-31T00:00:00+05:30',
  headlineEn: 'KSR COCONUTS IS LIVE ON PLAY STORE SOON',
  subtextEn: 'Dec 31 12:00 AM Midnight → Jan 1 New Year Launch',
  allowDismiss: true,
};

const DEFAULT_MORNING_BANNER: ScheduledBannerState = {
  enabled: false,
  startTime: '05:00',
  endTime: '09:00',
  allowDismiss: true,
  titleEn: '5:30 AM Fresh Harvest Live!',
  titleTe: 'ఉదయం 5:30 తాజా పంట సిద్ధంగా ఉంది!',
  messageEn: 'Early morning farm-fresh tender coconuts from Ethakota are ready for dispatch.',
  messageTe: 'ఈతకోట తోటల నుండి ఉదయాన్నే కోసిన తాజా కొబ్బరి బొండాలు డెలివరీకి సిద్ధంగా ఉన్నాయి.',
};

const DEFAULT_NIGHT_BANNER: ScheduledBannerState = {
  enabled: false,
  startTime: '22:00',
  endTime: '05:00',
  allowDismiss: true,
  titleEn: 'Orchards Resting for Tonight',
  titleTe: 'రాత్రి తోట విశ్రాంతి సమయం',
  messageEn: 'Pre-book your 5:30 AM morning tender coconuts now for early doorstep delivery.',
  messageTe: 'రేపు ఉదయం 5:30 డెలివరీ కోసం ఇప్పుడే మీ తాజా కొబ్బరి బొండాలను బుక్ చేసుకోండి.',
};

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
  const [morningForm, setMorningForm] = useState<ScheduledBannerState>(DEFAULT_MORNING_BANNER);
  const [nightForm, setNightForm] = useState<ScheduledBannerState>(DEFAULT_NIGHT_BANNER);
  const [countdownForm, setCountdownForm] = useState<LaunchCountdownState>(DEFAULT_COUNTDOWN);
  const [activeTheme, setActiveTheme] = useState<SeasonalThemeKey>('default');
  const [purlyEditEnabled, setPurlyEditEnabled] = useState<boolean>(true);
  const [savingTheme, setSavingTheme] = useState(false);
  const [savingPurly, setSavingPurly] = useState(false);
  const [loading, setLoading] = useState(true);
  const [toggling, setToggling] = useState(false);
  const [saving, setSaving] = useState(false);
  const [savingScheduled, setSavingScheduled] = useState(false);
  const [savingCountdown, setSavingCountdown] = useState(false);
  const [statusMsg, setStatusMsg] = useState('');
  const [error, setError] = useState('');

  const load = useCallback(async (signal?: AbortSignal) => {
    try {
      const res = await fetch('/api/admin/settings', { signal });
      const raw = await res.text();
      let data: { settings?: FullSettings; error?: string } = {};
      try {
        data = raw ? JSON.parse(raw) : {};
      } catch {
        throw new Error(
          res.ok
            ? 'Invalid response from /api/admin/settings'
            : `Backend error (${res.status}): ${raw.slice(0, 120)}`
        );
      }
      if (!res.ok) throw new Error(data.error || 'Failed to load settings');
      const s = data.settings!;
      setFullSettings(s);
      setForm({ ...DEFAULT_MAINTENANCE, ...(s?.maintenanceBanner || {}) });
      setMorningForm({ ...DEFAULT_MORNING_BANNER, ...(s?.morningBanner || {}) });
      setNightForm({ ...DEFAULT_NIGHT_BANNER, ...(s?.nightBanner || {}) });
      setCountdownForm({ ...DEFAULT_COUNTDOWN, ...(s?.launchCountdown || {}) });
      setActiveTheme((s?.appTheme?.activeTheme as SeasonalThemeKey) || 'default');
      setPurlyEditEnabled(s?.purlyEditPopup?.enabled ?? true);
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
        morningBanner: morningForm,
        nightBanner: nightForm,
      }),
    });
    const data = await res.json();
    if (!res.ok) throw new Error(data.error || 'Failed to update maintenance state');
    setFullSettings(data.settings);
    setForm({ ...DEFAULT_MAINTENANCE, ...(data.settings?.maintenanceBanner || nextState) });
    setMorningForm({ ...DEFAULT_MORNING_BANNER, ...(data.settings?.morningBanner || morningForm) });
    setNightForm({ ...DEFAULT_NIGHT_BANNER, ...(data.settings?.nightBanner || nightForm) });
    setStatusMsg(msg);
  };

  const handleTogglePurlyEdit = async () => {
    if (!fullSettings) return;
    setSavingPurly(true);
    setError('');
    setStatusMsg('');
    const nextEnabled = !purlyEditEnabled;
    try {
      const res = await fetch('/api/admin/settings', {
        method: 'PUT',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          ...fullSettings,
          purlyEditPopup: { enabled: nextEnabled },
          appTheme: { activeTheme },
          launchCountdown: countdownForm,
          maintenanceBanner: form,
          morningBanner: morningForm,
          nightBanner: nightForm,
        }),
      });
      const data = await res.json();
      if (!res.ok) throw new Error(data.error || 'Failed to update PurlyEdit popup');
      setFullSettings(data.settings);
      setPurlyEditEnabled(nextEnabled);
      setStatusMsg(
        nextEnabled
          ? 'PurlyEdit Agency startup popup turned ON in app.'
          : 'PurlyEdit Agency startup popup turned OFF in app.'
      );
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to update PurlyEdit popup');
    } finally {
      setSavingPurly(false);
    }
  };

  const handleSelectTheme = async (themeKey: SeasonalThemeKey) => {
    if (!fullSettings) return;
    setSavingTheme(true);
    setError('');
    setStatusMsg('');
    try {
      const res = await fetch('/api/admin/settings', {
        method: 'PUT',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          ...fullSettings,
          appTheme: { activeTheme: themeKey },
          launchCountdown: countdownForm,
          maintenanceBanner: form,
          morningBanner: morningForm,
          nightBanner: nightForm,
        }),
      });
      const data = await res.json();
      if (!res.ok) throw new Error(data.error || 'Failed to save theme');
      setFullSettings(data.settings);
      setActiveTheme(themeKey);
      setStatusMsg(`App seasonal theme switched to "${themeKey}" and synced!`);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to save theme');
    } finally {
      setSavingTheme(false);
    }
  };

  const handleSaveCountdown = async (nextCountdown: LaunchCountdownState, customMsg?: string) => {
    if (!fullSettings) return;
    setSavingCountdown(true);
    setError('');
    setStatusMsg('');
    try {
      const res = await fetch('/api/admin/settings', {
        method: 'PUT',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          ...fullSettings,
          launchCountdown: nextCountdown,
          maintenanceBanner: form,
          morningBanner: morningForm,
          nightBanner: nightForm,
        }),
      });
      const data = await res.json();
      if (!res.ok) throw new Error(data.error || 'Failed to save countdown');
      setFullSettings(data.settings);
      setCountdownForm({ ...DEFAULT_COUNTDOWN, ...(data.settings?.launchCountdown || nextCountdown) });
      setStatusMsg(
        customMsg ||
          (nextCountdown.enabled
            ? 'Play Store Launch Countdown popup is now ON in the app!'
            : 'Play Store Launch Countdown popup turned OFF.')
      );
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to save countdown');
    } finally {
      setSavingCountdown(false);
    }
  };

  const handleSaveScheduledBanners = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!fullSettings) return;
    setSavingScheduled(true);
    setError('');
    setStatusMsg('');
    try {
      const res = await fetch('/api/admin/settings', {
        method: 'PUT',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          ...fullSettings,
          maintenanceBanner: form,
          morningBanner: morningForm,
          nightBanner: nightForm,
        }),
      });
      const data = await res.json();
      if (!res.ok) throw new Error(data.error || 'Failed to save scheduled banners');
      setFullSettings(data.settings);
      setStatusMsg('Morning & Night scheduled app banners saved and synced!');
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to save scheduled banners');
    } finally {
      setSavingScheduled(false);
    }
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

      {/* Scheduled Morning & Night App Banners */}
      <form
        id="scheduled-banners"
        onSubmit={handleSaveScheduledBanners}
        className="bg-[#0b1911] border border-emerald-500/15 rounded-2xl p-6 space-y-6"
      >
        <div>
          <h2 className="text-lg font-bold text-white flex items-center gap-2">
            <Sunrise className="w-5 h-5 text-amber-400" />
            Scheduled App Banners (Morning Fresh &amp; Night Sleep)
          </h2>
          <p className="text-xs text-neutral-400 mt-1">
            Automatically display custom banners in the Flutter app during your chosen time windows.
          </p>
        </div>

        <div className="grid grid-cols-1 lg:grid-cols-2 gap-5">
          {/* Early Morning Fresh Startup Banner */}
          <div className="p-4 rounded-2xl bg-[#07110b] border border-amber-500/25 space-y-3">
            <div className="flex items-center justify-between">
              <div className="flex items-center gap-2">
                <Sunrise className="w-4 h-4 text-amber-400" />
                <span className="text-sm font-bold text-white">Early Morning Fresh Banner</span>
              </div>
              <label className="inline-flex items-center gap-2 text-xs text-neutral-200 cursor-pointer">
                <input
                  type="checkbox"
                  checked={morningForm.enabled}
                  onChange={(e) => setMorningForm({ ...morningForm, enabled: e.target.checked })}
                />
                <span>Enabled</span>
              </label>
            </div>

            <div className="grid grid-cols-2 gap-3">
              <div>
                <label className="block text-[11px] text-neutral-400 mb-1">Start Time</label>
                <input
                  type="time"
                  value={morningForm.startTime}
                  onChange={(e) => setMorningForm({ ...morningForm, startTime: e.target.value })}
                  className="w-full px-3 py-1.5 rounded-xl bg-black/40 border border-white/10 text-xs text-white"
                />
              </div>
              <div>
                <label className="block text-[11px] text-neutral-400 mb-1">End Time</label>
                <input
                  type="time"
                  value={morningForm.endTime}
                  onChange={(e) => setMorningForm({ ...morningForm, endTime: e.target.value })}
                  className="w-full px-3 py-1.5 rounded-xl bg-black/40 border border-white/10 text-xs text-white"
                />
              </div>
            </div>

            <label className="inline-flex items-center gap-2 text-xs text-neutral-300 cursor-pointer">
              <input
                type="checkbox"
                checked={morningForm.allowDismiss}
                onChange={(e) => setMorningForm({ ...morningForm, allowDismiss: e.target.checked })}
              />
              <span>Allow user to dismiss &amp; continue shopping</span>
            </label>

            <input
              value={morningForm.titleEn}
              onChange={(e) => setMorningForm({ ...morningForm, titleEn: e.target.value })}
              placeholder="Title (English)"
              className="w-full px-3 py-2 rounded-xl bg-black/40 border border-white/10 text-xs text-white"
            />
            <input
              value={morningForm.titleTe}
              onChange={(e) => setMorningForm({ ...morningForm, titleTe: e.target.value })}
              placeholder="Title (Telugu)"
              className="w-full px-3 py-2 rounded-xl bg-black/40 border border-white/10 text-xs text-white"
            />
            <textarea
              rows={2}
              value={morningForm.messageEn}
              onChange={(e) => setMorningForm({ ...morningForm, messageEn: e.target.value })}
              placeholder="Message (English)"
              className="w-full px-3 py-2 rounded-xl bg-black/40 border border-white/10 text-xs text-white"
            />
            <textarea
              rows={2}
              value={morningForm.messageTe}
              onChange={(e) => setMorningForm({ ...morningForm, messageTe: e.target.value })}
              placeholder="Message (Telugu)"
              className="w-full px-3 py-2 rounded-xl bg-black/40 border border-white/10 text-xs text-white"
            />
          </div>

          {/* Night Sleep Banner */}
          <div className="p-4 rounded-2xl bg-[#07110b] border border-indigo-500/25 space-y-3">
            <div className="flex items-center justify-between">
              <div className="flex items-center gap-2">
                <Moon className="w-4 h-4 text-indigo-400" />
                <span className="text-sm font-bold text-white">Night Sleep Banner</span>
              </div>
              <label className="inline-flex items-center gap-2 text-xs text-neutral-200 cursor-pointer">
                <input
                  type="checkbox"
                  checked={nightForm.enabled}
                  onChange={(e) => setNightForm({ ...nightForm, enabled: e.target.checked })}
                />
                <span>Enabled</span>
              </label>
            </div>

            <div className="grid grid-cols-2 gap-3">
              <div>
                <label className="block text-[11px] text-neutral-400 mb-1">Start Time (e.g. 22:00)</label>
                <input
                  type="time"
                  value={nightForm.startTime}
                  onChange={(e) => setNightForm({ ...nightForm, startTime: e.target.value })}
                  className="w-full px-3 py-1.5 rounded-xl bg-black/40 border border-white/10 text-xs text-white"
                />
              </div>
              <div>
                <label className="block text-[11px] text-neutral-400 mb-1">End Time (e.g. 05:00)</label>
                <input
                  type="time"
                  value={nightForm.endTime}
                  onChange={(e) => setNightForm({ ...nightForm, endTime: e.target.value })}
                  className="w-full px-3 py-1.5 rounded-xl bg-black/40 border border-white/10 text-xs text-white"
                />
              </div>
            </div>

            <label className="inline-flex items-center gap-2 text-xs text-neutral-300 cursor-pointer">
              <input
                type="checkbox"
                checked={nightForm.allowDismiss}
                onChange={(e) => setNightForm({ ...nightForm, allowDismiss: e.target.checked })}
              />
              <span>Allow user to dismiss &amp; pre-order</span>
            </label>

            <input
              value={nightForm.titleEn}
              onChange={(e) => setNightForm({ ...nightForm, titleEn: e.target.value })}
              placeholder="Title (English)"
              className="w-full px-3 py-2 rounded-xl bg-black/40 border border-white/10 text-xs text-white"
            />
            <input
              value={nightForm.titleTe}
              onChange={(e) => setNightForm({ ...nightForm, titleTe: e.target.value })}
              placeholder="Title (Telugu)"
              className="w-full px-3 py-2 rounded-xl bg-black/40 border border-white/10 text-xs text-white"
            />
            <textarea
              rows={2}
              value={nightForm.messageEn}
              onChange={(e) => setNightForm({ ...nightForm, messageEn: e.target.value })}
              placeholder="Message (English)"
              className="w-full px-3 py-2 rounded-xl bg-black/40 border border-white/10 text-xs text-white"
            />
            <textarea
              rows={2}
              value={nightForm.messageTe}
              onChange={(e) => setNightForm({ ...nightForm, messageTe: e.target.value })}
              placeholder="Message (Telugu)"
              className="w-full px-3 py-2 rounded-xl bg-black/40 border border-white/10 text-xs text-white"
            />
          </div>
        </div>

        <button
          type="submit"
          disabled={savingScheduled}
          className="inline-flex items-center gap-2 px-5 py-2.5 rounded-xl bg-emerald-600 hover:bg-emerald-500 text-sm font-semibold text-white cursor-pointer disabled:opacity-50"
        >
          <Check className="w-4 h-4" />
          <span>{savingScheduled ? 'Saving...' : 'Save Scheduled Morning & Night Banners'}</span>
        </button>
      </form>

      {/* Play Store Launch Countdown Popup */}
      <form
        id="launch-countdown"
        onSubmit={(e) => {
          e.preventDefault();
          void handleSaveCountdown(countdownForm, 'Play Store Launch Countdown settings saved!');
        }}
        className="bg-[#0b1911] border border-emerald-500/20 rounded-2xl p-6 space-y-5"
      >
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
          <div>
            <h2 className="text-lg font-bold text-white flex items-center gap-2">
              <Timer className="w-5 h-5 text-emerald-400" />
              Play Store Launch Countdown Popup
            </h2>
            <p className="text-xs text-neutral-400 mt-1">
              Full-screen cinematic countdown popup in the Flutter app (Dec 31 12:00 AM → Jan 1 New Year).
            </p>
          </div>
          <button
            type="button"
            disabled={savingCountdown}
            onClick={() => void handleSaveCountdown({ ...countdownForm, enabled: !countdownForm.enabled })}
            className={`inline-flex items-center gap-2 px-4 py-2 rounded-xl text-xs font-bold cursor-pointer transition-colors ${
              countdownForm.enabled
                ? 'bg-emerald-500 text-[#07110b] hover:bg-emerald-400'
                : 'bg-white/10 text-neutral-200 hover:bg-white/15'
            }`}
          >
            <Power className="w-3.5 h-3.5" />
            <span>{countdownForm.enabled ? 'Countdown ON (Live)' : 'Countdown OFF'}</span>
          </button>
        </div>

        <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
          <div>
            <label className="block text-xs text-neutral-400 mb-1">
              Target Launch Date &amp; Time (ISO / IST)
            </label>
            <input
              value={countdownForm.targetDate}
              onChange={(e) => setCountdownForm({ ...countdownForm, targetDate: e.target.value })}
              placeholder="2026-12-31T00:00:00+05:30"
              className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
            />
          </div>
          <div className="flex items-end pb-2">
            <label className="inline-flex items-center gap-2 text-sm text-neutral-200 cursor-pointer">
              <input
                type="checkbox"
                checked={countdownForm.allowDismiss}
                onChange={(e) => setCountdownForm({ ...countdownForm, allowDismiss: e.target.checked })}
              />
              <span>Allow user to dismiss &amp; explore app</span>
            </label>
          </div>
          <div>
            <label className="block text-xs text-neutral-400 mb-1">Headline</label>
            <input
              value={countdownForm.headlineEn}
              onChange={(e) => setCountdownForm({ ...countdownForm, headlineEn: e.target.value })}
              className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
            />
          </div>
          <div>
            <label className="block text-xs text-neutral-400 mb-1">Event Window Subtext</label>
            <input
              value={countdownForm.subtextEn}
              onChange={(e) => setCountdownForm({ ...countdownForm, subtextEn: e.target.value })}
              className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
            />
          </div>
        </div>

        <button
          type="submit"
          disabled={savingCountdown}
          className="inline-flex items-center gap-2 px-5 py-2.5 rounded-xl bg-emerald-600 hover:bg-emerald-500 text-sm font-semibold text-white cursor-pointer disabled:opacity-50"
        >
          <Check className="w-4 h-4" />
          <span>{savingCountdown ? 'Saving...' : 'Save Countdown Settings'}</span>
        </button>
      </form>

      {/* Seasonal App Theme Switcher */}
      <div
        id="seasonal-theme"
        className="bg-[#0b1911] border border-emerald-500/20 rounded-2xl p-6 space-y-4"
      >
        <div className="flex items-center justify-between">
          <div>
            <h2 className="text-lg font-bold text-white flex items-center gap-2">
              <Snowflake className="w-5 h-5 text-sky-400" />
              Seasonal App Theme (Winter, Christmas, New Year &amp; Pongal)
            </h2>
            <p className="text-xs text-neutral-400 mt-1">
              Instantly change the Flutter app’s color palette, particles, and festive badge across all devices.
            </p>
          </div>
          {savingTheme && <span className="text-xs text-emerald-400 font-semibold">Syncing...</span>}
        </div>

        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-3">
          {SEASONAL_THEMES.map((t) => {
            const selected = activeTheme === t.key;
            return (
              <button
                key={t.key}
                type="button"
                disabled={savingTheme}
                onClick={() => void handleSelectTheme(t.key)}
                className={`text-left p-4 rounded-2xl border transition-all cursor-pointer ${
                  selected
                    ? 'bg-emerald-500/15 border-emerald-400 shadow-lg shadow-emerald-500/10'
                    : 'bg-[#07110b] border-white/10 hover:border-emerald-500/40'
                }`}
              >
                <div className="flex items-center justify-between">
                  <span className="text-xl">{t.badge}</span>
                  {selected && (
                    <span className="text-[10px] px-2 py-0.5 rounded-full bg-emerald-500 text-[#07110b] font-extrabold uppercase">
                      Active
                    </span>
                  )}
                </div>
                <div className="text-sm font-bold text-white mt-2">{t.label}</div>
                <div className="text-xs text-neutral-400 mt-0.5">{t.desc}</div>
              </button>
            );
          })}
        </div>
      </div>

      {/* PurlyEdit Agency Startup Popup Toggle */}
      <div className="bg-[#0b1911] border border-emerald-500/20 rounded-2xl p-6 flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
          <h2 className="text-base font-bold text-white flex items-center gap-2">
            <Sparkles className="w-4 h-4 text-rose-400" />
            PurlyEdit Agency Startup Popup
          </h2>
          <p className="text-xs text-neutral-400 mt-1">
            Show or hide the “Designed by PurlyEdit Agency” popup when users launch the Flutter app.
          </p>
        </div>
        <button
          type="button"
          disabled={savingPurly}
          onClick={() => void handleTogglePurlyEdit()}
          className={`inline-flex items-center gap-2 px-4 py-2 rounded-xl text-xs font-bold cursor-pointer transition-colors self-start sm:self-auto ${
            purlyEditEnabled
              ? 'bg-emerald-500 text-[#07110b] hover:bg-emerald-400'
              : 'bg-white/10 text-neutral-200 hover:bg-white/15'
          }`}
        >
          <Power className="w-3.5 h-3.5" />
          <span>{savingPurly ? 'Saving...' : purlyEditEnabled ? 'Popup ON' : 'Popup OFF'}</span>
        </button>
      </div>
    </div>
  );
}
