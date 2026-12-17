'use client';

import React, { useEffect, useState, useCallback } from 'react';
import { Check, Plus, Trash2 } from 'lucide-react';

interface SiteSettingsState {
  launchCountdown: { enabled: boolean; targetDate: string };
  announcementModal: {
    enabled: boolean;
    titleEn: string;
    titleTe: string;
    bodyEn: string;
    bodyTe: string;
    ctaEn: string;
    ctaTe: string;
  };
  whatsapp: { phoneNumber: string; defaultGreeting: string };
  maintenanceBanner: {
    enabled: boolean;
    mode: 'fullpage' | 'banner' | 'modal';
    allowDismiss: boolean;
    titleEn: string;
    titleTe: string;
    messageEn: string;
    messageTe: string;
    etaText: string;
  };
  homepageSections: {
    showProducts: boolean;
    showWholesale: boolean;
    showDelivery: boolean;
    showGallery: boolean;
    showReviews: boolean;
    showFaq: boolean;
  };
  aboutUs: {
    titleEn: string;
    titleTe: string;
    storyEn: string;
    storyTe: string;
  };
  contactInfo: {
    phone: string;
    email: string;
    addressEn: string;
    addressTe: string;
    hours: string;
  };
  legalPages: {
    privacyPolicy: string;
    termsOfService: string;
    refundPolicy: string;
  };
  purlyEditPopup: {
    enabled: boolean;
  };
}

interface ReviewDoc {
  _id: string;
  name: string;
  location: string;
  rating: number;
  text: { en: string; te: string };
  dateLabel: string;
}

interface FaqDoc {
  _id: string;
  question: { en: string; te: string };
  answer: { en: string; te: string };
}

const DEFAULT_MAINTENANCE_BANNER: SiteSettingsState['maintenanceBanner'] = {
  enabled: false,
  mode: 'banner',
  allowDismiss: true,
  titleEn: 'Scheduled Maintenance',
  titleTe: 'నిర్వహణ ప్రకటన',
  messageEn:
    'We are updating our harvest catalog. For urgent orders, reach us directly on WhatsApp.',
  messageTe:
    'మేము మా వెబ్‌సైట్‌ను అప్‌డేట్ చేస్తున్నాము. అత్యవసర ఆర్డర్ల కోసం వాట్సాప్‌లో సంప్రదించండి.',
  etaText: 'Back shortly',
};

function normalizeSettings(raw: Partial<SiteSettingsState>): SiteSettingsState {
  return {
    launchCountdown: raw.launchCountdown ?? {
      enabled: true,
      targetDate: '2026-07-01T10:00:00+05:30',
    },
    announcementModal: raw.announcementModal ?? {
      enabled: true,
      titleEn: '',
      titleTe: '',
      bodyEn: '',
      bodyTe: '',
      ctaEn: '',
      ctaTe: '',
    },
    whatsapp: raw.whatsapp ?? {
      phoneNumber: '919989152333',
      defaultGreeting: '🌴 KSR COCONUTS™',
    },
    maintenanceBanner: {
      ...DEFAULT_MAINTENANCE_BANNER,
      ...(raw.maintenanceBanner || {}),
    },
    homepageSections: {
      showProducts: true,
      showWholesale: true,
      showDelivery: true,
      showGallery: true,
      showReviews: true,
      showFaq: true,
      ...(raw.homepageSections || {}),
    },
    aboutUs: {
      titleEn: 'From Ethakota Groves to Your Doorstep',
      titleTe: 'ఈతకోట తోటల నుండి మీ ఇంటి వరకు',
      storyEn: '',
      storyTe: '',
      ...(raw.aboutUs || {}),
    },
    contactInfo: {
      phone: '+91 9989152333',
      email: 'ksrcoconuts@gmail.com',
      addressEn: 'Ethakota, East Godavari, AP - 533238',
      addressTe: '',
      hours: '6:00 AM – 8:00 PM (Daily)',
      ...(raw.contactInfo || {}),
    },
    legalPages: {
      privacyPolicy: '',
      termsOfService: '',
      refundPolicy: '',
      ...(raw.legalPages || {}),
    },
    purlyEditPopup: {
      enabled: raw.purlyEditPopup?.enabled ?? true,
    },
  };
}

export default function AdminContentPage() {
  const [tab, setTab] = useState<'settings' | 'reviews' | 'faqs'>('settings');
  const [settings, setSettings] = useState<SiteSettingsState | null>(null);
  const [reviews, setReviews] = useState<ReviewDoc[]>([]);
  const [faqs, setFaqs] = useState<FaqDoc[]>([]);
  const [message, setMessage] = useState('');
  const [error, setError] = useState('');
  const [saving, setSaving] = useState(false);

  const [newReview, setNewReview] = useState({
    name: '',
    location: '',
    rating: 5,
    textEn: '',
    textTe: '',
  });

  const [newFaq, setNewFaq] = useState({
    qEn: '',
    qTe: '',
    aEn: '',
    aTe: '',
  });

  const loadAll = useCallback(async (signal?: AbortSignal) => {
    try {
      const [sRes, rRes, fRes] = await Promise.all([
        fetch('/api/admin/settings', { signal }),
        fetch('/api/admin/reviews', { signal }),
        fetch('/api/admin/faqs', { signal }),
      ]);
      const [sData, rData, fData] = await Promise.all([sRes.json(), rRes.json(), fRes.json()]);
      if (!sRes.ok) throw new Error(sData.error || 'Failed to load settings');
      setSettings(normalizeSettings(sData.settings || {}));
      setReviews(rData.items || []);
      setFaqs(fData.items || []);
      setError('');
    } catch (err) {
      if (err instanceof DOMException && err.name === 'AbortError') return;
      setError(err instanceof Error ? err.message : 'Failed to load');
    }
  }, []);

  useEffect(() => {
    const controller = new AbortController();
    void Promise.resolve().then(() => loadAll(controller.signal));
    return () => controller.abort();
  }, [loadAll]);

  const saveSettings = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!settings) return;
    setSaving(true);
    setMessage('');
    setError('');
    try {
      const res = await fetch('/api/admin/settings', {
        method: 'PUT',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(settings),
      });
      const data = await res.json();
      if (!res.ok) throw new Error(data.error || 'Failed to save');
      setSettings(normalizeSettings(data.settings || settings));
      setMessage('Site settings saved.');
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to save');
    } finally {
      setSaving(false);
    }
  };

  const addReview = async (e: React.FormEvent) => {
    e.preventDefault();
    try {
      const res = await fetch('/api/admin/reviews', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          name: newReview.name,
          location: newReview.location,
          rating: Number(newReview.rating),
          text: { en: newReview.textEn, te: newReview.textTe },
        }),
      });
      if (!res.ok) throw new Error('Failed to add review');
      setNewReview({ name: '', location: '', rating: 5, textEn: '', textTe: '' });
      await loadAll();
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Error');
    }
  };

  const deleteReview = async (id: string) => {
    await fetch(`/api/admin/reviews/${id}`, { method: 'DELETE' });
    await loadAll();
  };

  const addFaq = async (e: React.FormEvent) => {
    e.preventDefault();
    try {
      const res = await fetch('/api/admin/faqs', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          question: { en: newFaq.qEn, te: newFaq.qTe },
          answer: { en: newFaq.aEn, te: newFaq.aTe },
        }),
      });
      if (!res.ok) throw new Error('Failed to add FAQ');
      setNewFaq({ qEn: '', qTe: '', aEn: '', aTe: '' });
      await loadAll();
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Error');
    }
  };

  const deleteFaq = async (id: string) => {
    await fetch(`/api/admin/faqs/${id}`, { method: 'DELETE' });
    await loadAll();
  };

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold text-white">Site Controls &amp; Content</h1>
        <p className="text-sm text-neutral-400 mt-1">
          Control the launch countdown, announcement modal, WhatsApp number, reviews, and FAQs.
        </p>
      </div>

      <div className="flex gap-2 border-b border-white/10 pb-2">
        {(
          [
            ['settings', 'Site Controls'],
            ['reviews', `Reviews (${reviews.length})`],
            ['faqs', `FAQs (${faqs.length})`],
          ] as const
        ).map(([key, label]) => (
          <button
            key={key}
            onClick={() => setTab(key)}
            className={`px-4 py-2 rounded-xl text-sm font-medium cursor-pointer transition-colors ${
              tab === key
                ? 'bg-emerald-500/20 text-emerald-300 border border-emerald-500/30'
                : 'text-neutral-400 hover:text-white hover:bg-white/5'
            }`}
          >
            {label}
          </button>
        ))}
      </div>

      {error && (
        <div className="p-3.5 rounded-xl bg-red-500/10 border border-red-500/30 text-red-300 text-sm">
          {error}
        </div>
      )}
      {message && (
        <div className="p-3.5 rounded-xl bg-emerald-500/10 border border-emerald-500/30 text-emerald-300 text-sm">
          {message}
        </div>
      )}

      {tab === 'settings' && settings && (
        <form onSubmit={saveSettings} className="space-y-6">
          <div className="p-6 rounded-2xl bg-[#0b1911] border border-amber-500/25 space-y-4">
            <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-2">
              <h2 className="text-base font-semibold text-white">Maintenance Popup / Banner</h2>
              <span className="text-[11px] px-2.5 py-0.5 rounded-full bg-amber-500/15 text-amber-300 border border-amber-500/25 w-fit">
                {settings.maintenanceBanner.enabled ? 'Active on Storefront' : 'Inactive'}
              </span>
            </div>

            <div className="flex flex-wrap gap-6">
              <label className="inline-flex items-center gap-2 text-sm text-neutral-200 cursor-pointer">
                <input
                  type="checkbox"
                  checked={settings.maintenanceBanner.enabled}
                  onChange={(e) =>
                    setSettings({
                      ...settings,
                      maintenanceBanner: {
                        ...settings.maintenanceBanner,
                        enabled: e.target.checked,
                      },
                    })
                  }
                />
                <span>Enable Maintenance Notice</span>
              </label>

              <label className="inline-flex items-center gap-2 text-sm text-neutral-200 cursor-pointer">
                <input
                  type="checkbox"
                  checked={settings.maintenanceBanner.allowDismiss}
                  onChange={(e) =>
                    setSettings({
                      ...settings,
                      maintenanceBanner: {
                        ...settings.maintenanceBanner,
                        allowDismiss: e.target.checked,
                      },
                    })
                  }
                />
                <span>Allow Visitors to Dismiss</span>
              </label>
            </div>

            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              <div>
                <label className="block text-xs text-neutral-400 mb-1">Display Style</label>
                <select
                  value={settings.maintenanceBanner.mode}
                  onChange={(e) =>
                    setSettings({
                      ...settings,
                      maintenanceBanner: {
                        ...settings.maintenanceBanner,
                        mode: e.target.value as 'fullpage' | 'banner' | 'modal',
                      },
                    })
                  }
                  className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
                >
                  <option value="fullpage">Full Website Under Maintenance</option>
                  <option value="banner">Top Announcement Banner</option>
                  <option value="modal">Center Maintenance Popup Modal</option>
                </select>
              </div>
              <div>
                <label className="block text-xs text-neutral-400 mb-1">ETA / Status Badge</label>
                <input
                  value={settings.maintenanceBanner.etaText}
                  onChange={(e) =>
                    setSettings({
                      ...settings,
                      maintenanceBanner: {
                        ...settings.maintenanceBanner,
                        etaText: e.target.value,
                      },
                    })
                  }
                  placeholder="Back shortly"
                  className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
                />
              </div>
              <div>
                <label className="block text-xs text-neutral-400 mb-1">Title (EN)</label>
                <input
                  value={settings.maintenanceBanner.titleEn}
                  onChange={(e) =>
                    setSettings({
                      ...settings,
                      maintenanceBanner: {
                        ...settings.maintenanceBanner,
                        titleEn: e.target.value,
                      },
                    })
                  }
                  className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
                />
              </div>
              <div>
                <label className="block text-xs text-neutral-400 mb-1">Title (TE)</label>
                <input
                  value={settings.maintenanceBanner.titleTe}
                  onChange={(e) =>
                    setSettings({
                      ...settings,
                      maintenanceBanner: {
                        ...settings.maintenanceBanner,
                        titleTe: e.target.value,
                      },
                    })
                  }
                  className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
                />
              </div>
              <div>
                <label className="block text-xs text-neutral-400 mb-1">Message (EN)</label>
                <textarea
                  rows={2}
                  value={settings.maintenanceBanner.messageEn}
                  onChange={(e) =>
                    setSettings({
                      ...settings,
                      maintenanceBanner: {
                        ...settings.maintenanceBanner,
                        messageEn: e.target.value,
                      },
                    })
                  }
                  className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
                />
              </div>
              <div>
                <label className="block text-xs text-neutral-400 mb-1">Message (TE)</label>
                <textarea
                  rows={2}
                  value={settings.maintenanceBanner.messageTe}
                  onChange={(e) =>
                    setSettings({
                      ...settings,
                      maintenanceBanner: {
                        ...settings.maintenanceBanner,
                        messageTe: e.target.value,
                      },
                    })
                  }
                  className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
                />
              </div>
            </div>
          </div>

          <div className="p-6 rounded-2xl bg-[#0b1911] border border-emerald-500/15 space-y-4">
            <h2 className="text-base font-semibold text-white">Launch Countdown</h2>
            <label className="inline-flex items-center gap-2 text-sm text-neutral-200 cursor-pointer">
              <input
                type="checkbox"
                checked={settings.launchCountdown.enabled}
                onChange={(e) =>
                  setSettings({
                    ...settings,
                    launchCountdown: { ...settings.launchCountdown, enabled: e.target.checked },
                  })
                }
              />
              <span>Enable Launch Countdown Gate</span>
            </label>
            <div>
              <label className="block text-xs text-neutral-400 mb-1">
                Target Date (ISO with timezone, e.g. 2026-07-01T10:00:00+05:30)
              </label>
              <input
                value={settings.launchCountdown.targetDate}
                onChange={(e) =>
                  setSettings({
                    ...settings,
                    launchCountdown: { ...settings.launchCountdown, targetDate: e.target.value },
                  })
                }
                className="w-full max-w-md px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
              />
            </div>
          </div>

          <div className="p-6 rounded-2xl bg-[#0b1911] border border-emerald-500/15 space-y-4">
            <h2 className="text-base font-semibold text-white">Homepage Sections Visibility</h2>
            <div className="grid grid-cols-2 sm:grid-cols-3 gap-3 text-sm text-neutral-200">
              {([
                ['showProducts', 'Products'],
                ['showWholesale', 'Wholesale'],
                ['showDelivery', 'Delivery Zones'],
                ['showGallery', 'Gallery'],
                ['showReviews', 'Reviews'],
                ['showFaq', 'FAQs'],
              ] as const).map(([key, label]) => (
                <label key={key} className="inline-flex items-center gap-2 cursor-pointer">
                  <input
                    type="checkbox"
                    checked={settings.homepageSections[key]}
                    onChange={(e) =>
                      setSettings({
                        ...settings,
                        homepageSections: { ...settings.homepageSections, [key]: e.target.checked },
                      })
                    }
                  />
                  <span>{label}</span>
                </label>
              ))}
            </div>
          </div>

          <div className="p-6 rounded-2xl bg-[#0b1911] border border-emerald-500/15 space-y-4">
            <h2 className="text-base font-semibold text-white">About Us &amp; Contact Information</h2>
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              <input value={settings.aboutUs.titleEn} onChange={(e) => setSettings({ ...settings, aboutUs: { ...settings.aboutUs, titleEn: e.target.value } })} placeholder="About Title (EN)" className="px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white" />
              <input value={settings.aboutUs.titleTe} onChange={(e) => setSettings({ ...settings, aboutUs: { ...settings.aboutUs, titleTe: e.target.value } })} placeholder="About Title (TE)" className="px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white" />
              <textarea rows={2} value={settings.aboutUs.storyEn} onChange={(e) => setSettings({ ...settings, aboutUs: { ...settings.aboutUs, storyEn: e.target.value } })} placeholder="About Story (EN)" className="px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white" />
              <textarea rows={2} value={settings.aboutUs.storyTe} onChange={(e) => setSettings({ ...settings, aboutUs: { ...settings.aboutUs, storyTe: e.target.value } })} placeholder="About Story (TE)" className="px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white" />
              <input value={settings.contactInfo.phone} onChange={(e) => setSettings({ ...settings, contactInfo: { ...settings.contactInfo, phone: e.target.value } })} placeholder="Contact Phone" className="px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white" />
              <input value={settings.contactInfo.email} onChange={(e) => setSettings({ ...settings, contactInfo: { ...settings.contactInfo, email: e.target.value } })} placeholder="Contact Email" className="px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white" />
              <input value={settings.contactInfo.addressEn} onChange={(e) => setSettings({ ...settings, contactInfo: { ...settings.contactInfo, addressEn: e.target.value } })} placeholder="Address (EN)" className="px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white" />
              <input value={settings.contactInfo.hours} onChange={(e) => setSettings({ ...settings, contactInfo: { ...settings.contactInfo, hours: e.target.value } })} placeholder="Business Hours" className="px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white" />
            </div>
          </div>

          <div className="p-6 rounded-2xl bg-[#0b1911] border border-emerald-500/15 space-y-4">
            <h2 className="text-base font-semibold text-white">Legal Pages (Privacy Policy, Terms &amp; Refund)</h2>
            <div className="space-y-3">
              <textarea rows={3} value={settings.legalPages.privacyPolicy} onChange={(e) => setSettings({ ...settings, legalPages: { ...settings.legalPages, privacyPolicy: e.target.value } })} placeholder="Privacy Policy" className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white" />
              <textarea rows={3} value={settings.legalPages.termsOfService} onChange={(e) => setSettings({ ...settings, legalPages: { ...settings.legalPages, termsOfService: e.target.value } })} placeholder="Terms of Service" className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white" />
              <textarea rows={3} value={settings.legalPages.refundPolicy} onChange={(e) => setSettings({ ...settings, legalPages: { ...settings.legalPages, refundPolicy: e.target.value } })} placeholder="Refund Policy" className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white" />
            </div>
          </div>

          <div className="p-6 rounded-2xl bg-[#0b1911] border border-emerald-500/15 space-y-3">
            <h2 className="text-base font-semibold text-white">Flutter App — PurlyEdit Startup Popup</h2>
            <p className="text-xs text-neutral-400">
              Control whether the PurlyEdit agency popup appears automatically when users open the Flutter mobile app.
            </p>
            <label className="inline-flex items-center gap-2.5 text-sm text-neutral-200 cursor-pointer">
              <input
                type="checkbox"
                checked={settings.purlyEditPopup.enabled}
                onChange={(e) =>
                  setSettings({
                    ...settings,
                    purlyEditPopup: { enabled: e.target.checked },
                  })
                }
              />
              <span>
                {settings.purlyEditPopup.enabled
                  ? 'ON — Show PurlyEdit Popup on App Launch'
                  : 'OFF — Hide PurlyEdit Startup Popup'}
              </span>
            </label>
          </div>

          <div className="p-6 rounded-2xl bg-[#0b1911] border border-emerald-500/15 space-y-4">
            <h2 className="text-base font-semibold text-white">Announcement Modal</h2>
            <label className="inline-flex items-center gap-2 text-sm text-neutral-200 cursor-pointer">
              <input
                type="checkbox"
                checked={settings.announcementModal.enabled}
                onChange={(e) =>
                  setSettings({
                    ...settings,
                    announcementModal: {
                      ...settings.announcementModal,
                      enabled: e.target.checked,
                    },
                  })
                }
              />
              <span>Show Announcement Popup on Visit</span>
            </label>
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              <div>
                <label className="block text-xs text-neutral-400 mb-1">Title (EN)</label>
                <input
                  value={settings.announcementModal.titleEn}
                  onChange={(e) =>
                    setSettings({
                      ...settings,
                      announcementModal: { ...settings.announcementModal, titleEn: e.target.value },
                    })
                  }
                  className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
                />
              </div>
              <div>
                <label className="block text-xs text-neutral-400 mb-1">Title (TE)</label>
                <input
                  value={settings.announcementModal.titleTe}
                  onChange={(e) =>
                    setSettings({
                      ...settings,
                      announcementModal: { ...settings.announcementModal, titleTe: e.target.value },
                    })
                  }
                  className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
                />
              </div>
              <div>
                <label className="block text-xs text-neutral-400 mb-1">Body (EN)</label>
                <textarea
                  rows={2}
                  value={settings.announcementModal.bodyEn}
                  onChange={(e) =>
                    setSettings({
                      ...settings,
                      announcementModal: { ...settings.announcementModal, bodyEn: e.target.value },
                    })
                  }
                  className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
                />
              </div>
              <div>
                <label className="block text-xs text-neutral-400 mb-1">Body (TE)</label>
                <textarea
                  rows={2}
                  value={settings.announcementModal.bodyTe}
                  onChange={(e) =>
                    setSettings({
                      ...settings,
                      announcementModal: { ...settings.announcementModal, bodyTe: e.target.value },
                    })
                  }
                  className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
                />
              </div>
            </div>
          </div>

          <div className="p-6 rounded-2xl bg-[#0b1911] border border-emerald-500/15 space-y-4">
            <h2 className="text-base font-semibold text-white">WhatsApp Business</h2>
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              <div>
                <label className="block text-xs text-neutral-400 mb-1">
                  Phone Number (with country code, no +)
                </label>
                <input
                  value={settings.whatsapp.phoneNumber}
                  onChange={(e) =>
                    setSettings({
                      ...settings,
                      whatsapp: { ...settings.whatsapp, phoneNumber: e.target.value },
                    })
                  }
                  className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
                />
              </div>
              <div>
                <label className="block text-xs text-neutral-400 mb-1">Default Brand Header</label>
                <input
                  value={settings.whatsapp.defaultGreeting}
                  onChange={(e) =>
                    setSettings({
                      ...settings,
                      whatsapp: { ...settings.whatsapp, defaultGreeting: e.target.value },
                    })
                  }
                  className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
                />
              </div>
            </div>
          </div>

          <button
            type="submit"
            disabled={saving}
            className="inline-flex items-center gap-2 px-5 py-2.5 rounded-xl bg-emerald-600 hover:bg-emerald-500 text-sm font-semibold text-white cursor-pointer disabled:opacity-50"
          >
            <Check className="w-4 h-4" />
            <span>{saving ? 'Saving...' : 'Save Site Controls'}</span>
          </button>
        </form>
      )}

      {tab === 'reviews' && (
        <div className="space-y-6">
          <form
            onSubmit={addReview}
            className="p-5 rounded-2xl bg-[#0b1911] border border-emerald-500/15 space-y-4"
          >
            <h2 className="text-base font-semibold text-white">Add Customer Review</h2>
            <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
              <input
                required
                placeholder="Customer Name"
                value={newReview.name}
                onChange={(e) => setNewReview({ ...newReview, name: e.target.value })}
                className="px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
              />
              <input
                required
                placeholder="Role / City (e.g. Hotel Owner, Rajahmundry)"
                value={newReview.location}
                onChange={(e) => setNewReview({ ...newReview, location: e.target.value })}
                className="px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
              />
              <input
                type="number"
                min="1"
                max="5"
                value={newReview.rating}
                onChange={(e) => setNewReview({ ...newReview, rating: Number(e.target.value) })}
                className="px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
              />
            </div>
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              <textarea
                required
                rows={2}
                placeholder="Review Text (English)"
                value={newReview.textEn}
                onChange={(e) => setNewReview({ ...newReview, textEn: e.target.value })}
                className="px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
              />
              <textarea
                rows={2}
                placeholder="Review Text (Telugu)"
                value={newReview.textTe}
                onChange={(e) => setNewReview({ ...newReview, textTe: e.target.value })}
                className="px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
              />
            </div>
            <button
              type="submit"
              className="inline-flex items-center gap-2 px-4 py-2 rounded-xl bg-emerald-600 hover:bg-emerald-500 text-sm font-semibold text-white cursor-pointer"
            >
              <Plus className="w-4 h-4" />
              <span>Add Review</span>
            </button>
          </form>

          <div className="space-y-3">
            {reviews.map((r) => (
              <div
                key={r._id}
                className="p-4 rounded-2xl bg-[#0b1911] border border-white/10 flex items-start justify-between gap-4"
              >
                <div>
                  <div className="font-semibold text-white text-sm">
                    {r.name} <span className="text-xs text-emerald-400">({r.rating}★)</span>
                  </div>
                  <div className="text-xs text-neutral-400">{r.location}</div>
                  <p className="text-sm text-neutral-300 mt-2">{r.text.en}</p>
                </div>
                <button
                  onClick={() => deleteReview(r._id)}
                  className="p-1.5 rounded-lg text-red-400 hover:bg-red-500/10 cursor-pointer"
                >
                  <Trash2 className="w-4 h-4" />
                </button>
              </div>
            ))}
          </div>
        </div>
      )}

      {tab === 'faqs' && (
        <div className="space-y-6">
          <form
            onSubmit={addFaq}
            className="p-5 rounded-2xl bg-[#0b1911] border border-emerald-500/15 space-y-4"
          >
            <h2 className="text-base font-semibold text-white">Add FAQ</h2>
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              <input
                required
                placeholder="Question (English)"
                value={newFaq.qEn}
                onChange={(e) => setNewFaq({ ...newFaq, qEn: e.target.value })}
                className="px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
              />
              <input
                placeholder="Question (Telugu)"
                value={newFaq.qTe}
                onChange={(e) => setNewFaq({ ...newFaq, qTe: e.target.value })}
                className="px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
              />
              <textarea
                required
                rows={2}
                placeholder="Answer (English)"
                value={newFaq.aEn}
                onChange={(e) => setNewFaq({ ...newFaq, aEn: e.target.value })}
                className="px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
              />
              <textarea
                rows={2}
                placeholder="Answer (Telugu)"
                value={newFaq.aTe}
                onChange={(e) => setNewFaq({ ...newFaq, aTe: e.target.value })}
                className="px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
              />
            </div>
            <button
              type="submit"
              className="inline-flex items-center gap-2 px-4 py-2 rounded-xl bg-emerald-600 hover:bg-emerald-500 text-sm font-semibold text-white cursor-pointer"
            >
              <Plus className="w-4 h-4" />
              <span>Add FAQ</span>
            </button>
          </form>

          <div className="space-y-3">
            {faqs.map((f) => (
              <div
                key={f._id}
                className="p-4 rounded-2xl bg-[#0b1911] border border-white/10 flex items-start justify-between gap-4"
              >
                <div>
                  <div className="font-semibold text-white text-sm">{f.question.en}</div>
                  <p className="text-sm text-neutral-400 mt-1">{f.answer.en}</p>
                </div>
                <button
                  onClick={() => deleteFaq(f._id)}
                  className="p-1.5 rounded-lg text-red-400 hover:bg-red-500/10 cursor-pointer"
                >
                  <Trash2 className="w-4 h-4" />
                </button>
              </div>
            ))}
          </div>
        </div>
      )}
    </div>
  );
}
