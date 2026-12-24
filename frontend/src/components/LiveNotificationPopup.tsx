'use client';

import React, { useEffect, useState } from 'react';
import { BellRing, X } from 'lucide-react';
import { useApp, type PushNotificationItem } from '@/context/AppContext';

const SEEN_KEY = 'ksr_seen_live_notifs_v1';

export function LiveNotificationPopup() {
  const { siteData } = useApp();
  const [active, setActive] = useState<PushNotificationItem | null>(null);

  useEffect(() => {
    const list = (siteData.notifications || []).filter(
      (n) => n.target === 'all' || n.target === 'website'
    );
    if (list.length === 0) return;

    let seenIds: string[] = [];
    try {
      seenIds = JSON.parse(localStorage.getItem(SEEN_KEY) || '[]');
    } catch {
      seenIds = [];
    }

    const latest = list[0];
    const id = latest._id || `${latest.title}_${latest.createdAt || ''}`;
    if (!id || seenIds.includes(id)) return;

    // Only popup alerts created within the last 24 hours
    if (latest.createdAt) {
      const ageMs = Date.now() - new Date(latest.createdAt).getTime();
      if (ageMs > 24 * 60 * 60 * 1000) return;
    }

    setActive(latest);
  }, [siteData.notifications]);

  if (!active) return null;

  const dismiss = () => {
    const id = active._id || `${active.title}_${active.createdAt || ''}`;
    try {
      const prev = JSON.parse(localStorage.getItem(SEEN_KEY) || '[]') as string[];
      if (id && !prev.includes(id)) {
        localStorage.setItem(SEEN_KEY, JSON.stringify([id, ...prev].slice(0, 30)));
      }
    } catch {
      // Ignore storage errors
    }
    setActive(null);
  };

  return (
    <div className="fixed inset-0 z-[70] flex items-center justify-center bg-black/60 backdrop-blur-sm p-4">
      <div className="w-full max-w-md rounded-3xl bg-[#0c1b12] border border-emerald-500/35 p-6 shadow-2xl text-white">
        <div className="flex items-start justify-between gap-3">
          <div className="flex items-center gap-3">
            <div className="w-11 h-11 rounded-2xl bg-emerald-500/20 border border-emerald-500/35 flex items-center justify-center text-emerald-400">
              <BellRing className="w-5 h-5" />
            </div>
            <div>
              <div className="text-[10px] font-extrabold uppercase tracking-wider text-emerald-400">
                KSR Coconuts Alert
              </div>
              <h3 className="text-lg font-bold text-white leading-snug">{active.title}</h3>
            </div>
          </div>
          <button
            onClick={dismiss}
            className="p-1.5 rounded-lg text-neutral-400 hover:text-white hover:bg-white/10 cursor-pointer"
            aria-label="Close alert"
          >
            <X className="w-5 h-5" />
          </button>
        </div>

        <p className="mt-4 text-sm text-neutral-200 leading-relaxed">{active.message}</p>

        <div className="mt-6 flex justify-end">
          <button
            onClick={dismiss}
            className="px-5 py-2.5 rounded-xl bg-emerald-500 hover:bg-emerald-400 text-[#042217] font-bold text-sm cursor-pointer"
          >
            Got it
          </button>
        </div>
      </div>
    </div>
  );
}
