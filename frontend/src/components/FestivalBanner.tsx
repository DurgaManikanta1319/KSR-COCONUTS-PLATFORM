'use client';

import React, { useState } from 'react';
import { motion } from 'framer-motion';
import { Sparkles, Copy, Check, MessageSquare, ChevronLeft, ChevronRight } from 'lucide-react';
import { useApp, FestivalBannerItem } from '@/context/AppContext';

const THEME_STYLES: Record<
  FestivalBannerItem['theme'],
  { bg: string; border: string; badge: string; accent: string; emoji: string }
> = {
  sankranti: {
    bg: 'from-amber-950/90 via-emerald-950/90 to-orange-950/90',
    border: 'border-amber-400/35',
    badge: 'bg-amber-400/20 text-amber-200 border-amber-300/30',
    accent: 'from-amber-400 to-orange-500 text-black',
    emoji: '🪁',
  },
  diwali: {
    bg: 'from-purple-950/90 via-[#1d0f2e]/90 to-amber-950/90',
    border: 'border-yellow-400/35',
    badge: 'bg-yellow-400/20 text-yellow-200 border-yellow-300/30',
    accent: 'from-yellow-400 to-amber-500 text-black',
    emoji: '🪔',
  },
  ugadi: {
    bg: 'from-emerald-950/90 via-[#0d2616]/90 to-lime-950/90',
    border: 'border-lime-400/35',
    badge: 'bg-lime-400/20 text-lime-200 border-lime-300/30',
    accent: 'from-lime-400 to-emerald-500 text-black',
    emoji: '🌿',
  },
  ganesh: {
    bg: 'from-orange-950/90 via-[#2a1208]/90 to-rose-950/90',
    border: 'border-orange-400/35',
    badge: 'bg-orange-400/20 text-orange-200 border-orange-300/30',
    accent: 'from-orange-400 to-rose-500 text-white',
    emoji: '🌺',
  },
  custom: {
    bg: 'from-emerald-950/90 via-[#0a1d14]/90 to-teal-950/90',
    border: 'border-emerald-400/35',
    badge: 'bg-emerald-400/20 text-emerald-200 border-emerald-300/30',
    accent: 'from-emerald-400 to-teal-500 text-black',
    emoji: '🌴',
  },
};

export const FestivalBanner: React.FC = () => {
  const { language, siteData } = useApp();
  const [activeIndex, setActiveIndex] = useState(0);
  const [copied, setCopied] = useState(false);

  const banners = siteData.festivalBanners || [];
  if (banners.length === 0) return null;

  const current = banners[activeIndex % banners.length];
  const style = THEME_STYLES[current.theme] || THEME_STYLES.custom;

  const title = language === 'te' && current.title.te ? current.title.te : current.title.en;
  const subtitle =
    language === 'te' && current.subtitle.te ? current.subtitle.te : current.subtitle.en;
  const cta =
    language === 'te' && current.ctaText?.te
      ? current.ctaText.te
      : current.ctaText?.en || 'Claim Offer on WhatsApp';

  const phone = siteData.settings.whatsapp?.phoneNumber || '919989152333';
  const waText = `🌴 KSR COCONUTS™\nFestival Offer: ${title}${
    current.offerCode ? `\nPromo Code: ${current.offerCode}` : ''
  }\nPlease share festival pricing & availability.`;
  const waUrl = `https://wa.me/${phone}?text=${encodeURIComponent(waText)}`;

  const handleCopyCode = () => {
    if (!current.offerCode) return;
    navigator.clipboard?.writeText(current.offerCode);
    setCopied(true);
    setTimeout(() => setCopied(false), 1800);
  };

  return (
    <section className="relative z-20 pt-24 pb-4 px-4 sm:px-6 lg:px-8 max-w-7xl mx-auto w-full">
      <motion.div
        key={current._id || activeIndex}
        initial={{ opacity: 0, y: 14 }}
        animate={{ opacity: 1, y: 0 }}
        transition={{ duration: 0.45 }}
        className={`relative rounded-3xl bg-gradient-to-r ${style.bg} border ${style.border} p-5 sm:p-7 shadow-[0_20px_50px_rgba(0,0,0,0.35)] backdrop-blur-xl overflow-hidden`}
      >
        {/* Animated shimmer */}
        <motion.div
          animate={{ x: ['-100%', '200%'] }}
          transition={{ duration: 4, repeat: Infinity, ease: 'easeInOut', repeatDelay: 2 }}
          className="absolute top-0 left-0 w-1/3 h-[2px] bg-gradient-to-r from-transparent via-white/60 to-transparent"
        />

        <div className="flex flex-col lg:flex-row lg:items-center lg:justify-between gap-5 relative z-10">
          <div className="flex items-start sm:items-center gap-4">
            {current.imageUrl ? (
              // eslint-disable-next-line @next/next/no-img-element
              <img
                src={current.imageUrl}
                alt={title}
                className="w-16 h-16 sm:w-20 sm:h-20 rounded-2xl object-cover border border-white/15 flex-shrink-0"
              />
            ) : (
              <motion.div
                animate={{ y: [0, -5, 0], rotate: [-4, 4, -4] }}
                transition={{ duration: 3, repeat: Infinity, ease: 'easeInOut' }}
                className="w-14 h-14 sm:w-16 sm:h-16 rounded-2xl bg-black/30 border border-white/15 flex items-center justify-center text-3xl flex-shrink-0"
              >
                {style.emoji}
              </motion.div>
            )}

            <div className="space-y-1.5">
              <div className="flex flex-wrap items-center gap-2">
                <span
                  className={`inline-flex items-center gap-1 text-[10px] font-extrabold uppercase tracking-widest px-2.5 py-0.5 rounded-full border ${style.badge}`}
                >
                  <Sparkles className="w-3 h-3" />
                  {current.badgeText || 'FESTIVAL SPECIAL'}
                </span>

                {current.offerCode && (
                  <button
                    onClick={handleCopyCode}
                    className="inline-flex items-center gap-1.5 text-[11px] font-mono font-bold px-2.5 py-0.5 rounded-full bg-black/40 hover:bg-black/60 text-white border border-white/15 cursor-pointer transition-colors"
                    title="Copy promo code"
                  >
                    <span>CODE: {current.offerCode}</span>
                    {copied ? (
                      <Check className="w-3 h-3 text-emerald-400" />
                    ) : (
                      <Copy className="w-3 h-3 text-neutral-300" />
                    )}
                  </button>
                )}
              </div>

              <h2 className="text-lg sm:text-2xl font-extrabold text-white leading-snug">
                {title}
              </h2>
              {subtitle && (
                <p className="text-xs sm:text-sm text-neutral-200/90 max-w-2xl">{subtitle}</p>
              )}
            </div>
          </div>

          <div className="flex items-center gap-2.5 self-start lg:self-center">
            {banners.length > 1 && (
              <div className="flex items-center gap-1 mr-1">
                <button
                  onClick={() =>
                    setActiveIndex((prev) => (prev - 1 + banners.length) % banners.length)
                  }
                  className="p-2 rounded-xl bg-black/30 hover:bg-black/50 text-white border border-white/10 cursor-pointer"
                  aria-label="Previous festival banner"
                >
                  <ChevronLeft className="w-4 h-4" />
                </button>
                <button
                  onClick={() => setActiveIndex((prev) => (prev + 1) % banners.length)}
                  className="p-2 rounded-xl bg-black/30 hover:bg-black/50 text-white border border-white/10 cursor-pointer"
                  aria-label="Next festival banner"
                >
                  <ChevronRight className="w-4 h-4" />
                </button>
              </div>
            )}

            <motion.a
              whileHover={{ scale: 1.03 }}
              whileTap={{ scale: 0.97 }}
              href={waUrl}
              target="_blank"
              rel="noopener noreferrer"
              className={`inline-flex items-center gap-2 px-5 py-2.5 rounded-2xl bg-gradient-to-r ${style.accent} font-bold text-xs sm:text-sm shadow-lg whitespace-nowrap`}
            >
              <MessageSquare className="w-4 h-4" />
              <span>{cta}</span>
            </motion.a>
          </div>
        </div>
      </motion.div>
    </section>
  );
};
