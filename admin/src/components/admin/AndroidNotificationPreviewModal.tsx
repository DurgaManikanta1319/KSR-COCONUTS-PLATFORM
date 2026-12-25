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
              'linear-gradient(180deg, #6E8F85 0%, #83A197 45%, #5D8075 100%)',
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

            {/* Dark Android Notification Card */}
            <div className="rounded-[20px] bg-[#2E302E] text-white p-3.5 shadow-xl border border-white/5">
              <div className="flex items-start gap-3">
                {/* KSR Coconuts App Icon */}
                <img
                  src="/logo.jpg"
                  alt="KSR Coconuts"
                  className="w-9 h-9 rounded-xl object-cover shrink-0 bg-white border border-white/10 mt-0.5"
                />

                <div className="flex-1 min-w-0">
                  {/* App Name + Timestamp + Collapse Chevron */}
                  <div className="flex items-center justify-between gap-2">
                    <span className="text-[12px] font-medium text-white/90 truncate">
                      KSR Coconuts
                    </span>
                    <span className="inline-flex items-center gap-0.5 text-[11px] text-white/65 shrink-0">
                      Just now
                      <ChevronUp className="w-3.5 h-3.5" />
                    </span>
                  </div>

                  {/* Bold Notification Title */}
                  <div className="text-[14px] font-bold text-white leading-snug mt-0.5 break-words">
                    {title.trim() || 'Notification Title'}
                  </div>

                  {/* Multi-line Notification Body */}
                  <div className="text-[13px] text-[#DCE0DC] leading-snug mt-1 whitespace-pre-wrap break-words">
                    {message.trim() || 'Your notification message preview will appear here.'}
                  </div>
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
              className="w-11 h-11 rounded-full bg-[#4B4F4D]/85 hover:bg-[#4B4F4D] text-white flex items-center justify-center shadow-lg transition-colors"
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
