'use client';

import { useEffect, useState } from 'react';
import { Bell, ChevronUp, Send, X, Wifi, Battery, Signal } from 'lucide-react';

interface AndroidNotificationPreviewModalProps {
  open: boolean;
  title: string;
  message: string;
  confirmLabel?: string;
  sending?: boolean;
  onClose: () => void;
  onConfirm?: () => void;
}

function formatShadeTime(d: Date) {
  let h = d.getHours() % 12;
  if (h === 0) h = 12;
  const m = String(d.getMinutes()).padStart(2, '0');
  const days = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  return {
    time: `${h}:${m}`,
    date: `${days[d.getDay()]} ${d.getDate()} ${months[d.getMonth()]}`,
  };
}

export default function AndroidNotificationPreviewModal({
  open,
  title,
  message,
  confirmLabel = 'Push Notification Now',
  sending = false,
  onClose,
  onConfirm,
}: AndroidNotificationPreviewModalProps) {
  const [now, setNow] = useState(() => new Date());

  useEffect(() => {
    if (!open) return;
    setNow(new Date());
  }, [open]);

  if (!open) return null;

  const { time, date } = formatShadeTime(now);

  return (
    <div className="fixed inset-0 z-[70] bg-black/80 backdrop-blur-sm flex items-center justify-center p-4">
      <div className="w-full max-w-[360px] flex flex-col items-center gap-3">
        {/* Android Phone Shade Frame */}
        <div
          className="w-full rounded-[32px] overflow-hidden shadow-2xl border border-white/15 flex flex-col justify-between min-h-[560px] relative select-none"
          style={{
            background:
              'linear-gradient(180deg, #4B7E69 0%, #376853 45%, #204A38 100%)',
          }}
        >
          {/* Top Status + Shade Header + Notification Card */}
          <div className="p-4 pt-3 space-y-3">
            {/* Android Status Bar */}
            <div className="flex items-center justify-end gap-1.5 text-white/95 text-[11px] font-medium px-1">
              <Wifi className="w-3.5 h-3.5" />
              <span className="text-[9px] leading-none font-bold border border-white/70 rounded px-0.5 py-[1px]">
                VoLTE
              </span>
              <Signal className="w-3.5 h-3.5" />
              <Battery className="w-4 h-4" />
              <span>88%</span>
            </div>

            {/* Shade Clock + Date + Notification Settings Bell */}
            <div className="flex items-center justify-between px-1">
              <div className="flex items-baseline gap-2 text-white">
                <span className="text-[26px] font-bold tracking-tight leading-none">
                  {time}
                </span>
                <span className="text-xs font-medium text-white/90">{date}</span>
              </div>
              <div className="w-8 h-8 rounded-full flex items-center justify-center text-white/90">
                <Bell className="w-5 h-5" />
              </div>
            </div>

            {/* Premium Dark Emerald KSR Notification Card */}
            <div
              className="rounded-[22px] text-white p-3.5 shadow-2xl relative overflow-hidden border border-[#9EE83B]/45"
              style={{
                background:
                  'linear-gradient(135deg, #115426 0%, #0A3C19 55%, #072A12 100%)',
              }}
            >
              {/* Soft Cream Wave Corner Accent */}
              <div
                className="absolute -bottom-6 -right-6 w-28 h-20 rounded-tl-[48px] bg-[#F5F9D8]/95 pointer-events-none"
                aria-hidden="true"
              />
              <div
                className="absolute bottom-2 right-2 w-12 h-12 rounded-full bg-[#7ED957]/25 blur-md pointer-events-none"
                aria-hidden="true"
              />

              <div className="relative z-10 space-y-2">
                {/* Top App Header Row */}
                <div className="flex items-center justify-between gap-2">
                  <div className="flex items-center gap-2 min-w-0">
                    <img
                      src="/logo.jpg"
                      alt="KSR Coconuts"
                      className="w-8 h-8 rounded-xl object-cover shrink-0 bg-white border border-lime-300/50 shadow"
                    />
                    <span className="text-[12.5px] font-bold text-white truncate">
                      KSR Coconuts
                    </span>
                  </div>
                  <span className="inline-flex items-center gap-0.5 text-[11px] text-white/80 shrink-0">
                    Just now
                    <ChevronUp className="w-3.5 h-3.5" />
                  </span>
                </div>

                {/* Bold Title with Lime Underline */}
                <div className="pr-10">
                  <div className="text-[15.5px] font-extrabold text-white leading-snug break-words">
                    {title.trim() || 'Good Morning! ☀️🥥🌴'}
                  </div>
                  <div className="h-[2.5px] w-16 rounded-full bg-gradient-to-r from-[#9EE83B] to-[#FDE047] mt-1" />
                </div>

                {/* Message Body */}
                <div className="text-[12.5px] text-emerald-50/95 leading-snug whitespace-pre-wrap break-words pr-12">
                  {message.trim() ||
                    'Start your day with freshness, happiness & positivity!'}
                </div>

                {/* Brand Pill + Tagline */}
                <div className="pt-1 flex flex-col items-start gap-1 pr-12">
                  <span className="inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full bg-[#E8F6B2] text-[#0A3817] text-[10.5px] font-extrabold tracking-wide shadow-sm">
                    💚 KSR COCONUTS
                  </span>
                  <span className="text-[11px] italic font-medium text-emerald-100/90">
                    Freshness You Can Trust! 🥥
                  </span>
                </div>
              </div>
            </div>
          </div>

          {/* Bottom Dismiss X Button inside Shade */}
          <div className="pb-6 flex justify-center">
            <button
              type="button"
              onClick={onClose}
              title="Close Preview"
              className="w-11 h-11 rounded-full bg-[#3A4D43]/90 hover:bg-[#4B6155] text-white flex items-center justify-center shadow-lg transition-colors"
            >
              <X className="w-5 h-5" />
            </button>
          </div>
        </div>

        {/* Action Buttons Below Preview */}
        <div className="w-full flex items-center gap-2.5">
          <button
            type="button"
            onClick={onClose}
            className="flex-1 py-2.5 px-4 rounded-xl bg-white/10 hover:bg-white/15 text-white text-sm font-semibold transition-colors"
          >
            Edit Message
          </button>
          {onConfirm && (
            <button
              type="button"
              disabled={sending}
              onClick={onConfirm}
              className="flex-[1.5] py-2.5 px-4 rounded-xl bg-emerald-500 hover:bg-emerald-400 disabled:opacity-50 text-[#07110b] text-sm font-bold inline-flex items-center justify-center gap-2 transition-colors"
            >
              <Send className="w-4 h-4" />
              <span>{sending ? 'Sending...' : confirmLabel}</span>
            </button>
          )}
        </div>
      </div>
    </div>
  );
}
