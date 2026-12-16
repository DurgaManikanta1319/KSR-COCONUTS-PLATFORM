'use client';

import React, { useState } from 'react';
import { motion } from 'framer-motion';
import { X, MessageSquare, Clock, PhoneCall, Palmtree, Sparkles } from 'lucide-react';
import { useApp } from '@/context/AppContext';

const FLOATING_COCONUTS = [
  { left: '8%', top: '16%', size: 42, delay: 0, duration: 7, rotate: -12 },
  { left: '85%', top: '14%', size: 52, delay: 1.2, duration: 8.5, rotate: 15 },
  { left: '14%', top: '76%', size: 48, delay: 0.6, duration: 9, rotate: 10 },
  { left: '82%', top: '74%', size: 38, delay: 1.8, duration: 7.5, rotate: -18 },
  { left: '48%', top: '8%', size: 32, delay: 2.2, duration: 6.5, rotate: 8 },
];

function AnimatedCoconutScene() {
  return (
    <div className="relative w-32 h-32 mx-auto mb-5 flex items-center justify-center">
      {/* Outer glowing orbital ring */}
      <motion.div
        animate={{ rotate: 360 }}
        transition={{ duration: 14, repeat: Infinity, ease: 'linear' }}
        className="absolute inset-0 rounded-full border border-dashed border-emerald-400/30"
      />
      <motion.div
        animate={{ rotate: -360 }}
        transition={{ duration: 20, repeat: Infinity, ease: 'linear' }}
        className="absolute inset-2 rounded-full border border-amber-400/20"
      />

      {/* Ambient radial glow */}
      <motion.div
        animate={{ scale: [1, 1.18, 1], opacity: [0.45, 0.75, 0.45] }}
        transition={{ duration: 3.2, repeat: Infinity, ease: 'easeInOut' }}
        className="absolute inset-4 rounded-full bg-gradient-to-tr from-emerald-500/30 via-teal-400/20 to-amber-400/25 blur-xl"
      />

      {/* Splashing water droplets */}
      {[
        { x: -34, y: -22, delay: 0 },
        { x: 36, y: -18, delay: 0.7 },
        { x: -28, y: 24, delay: 1.3 },
        { x: 30, y: 26, delay: 0.4 },
      ].map((drop, i) => (
        <motion.span
          key={i}
          animate={{
            x: [0, drop.x * 0.4, drop.x],
            y: [0, drop.y * 0.5 - 6, drop.y],
            opacity: [0, 0.9, 0],
            scale: [0.4, 1, 0.3],
          }}
          transition={{
            duration: 2.4,
            repeat: Infinity,
            delay: drop.delay,
            ease: 'easeOut',
          }}
          className="absolute w-2 h-2 rounded-full bg-sky-300/80 shadow-[0_0_8px_rgba(125,211,252,0.8)]"
        />
      ))}

      {/* Main bobbing coconut illustration */}
      <motion.div
        animate={{
          y: [0, -8, 0],
          rotate: [-3, 3, -3],
        }}
        transition={{
          duration: 3.6,
          repeat: Infinity,
          ease: 'easeInOut',
        }}
        className="relative z-10 drop-shadow-[0_12px_24px_rgba(16,185,129,0.35)]"
      >
        <svg width="82" height="82" viewBox="0 0 100 100" fill="none" xmlns="http://www.w3.org/2000/svg">
          <defs>
            <radialGradient id="cocoGrad" cx="35%" cy="30%" r="70%">
              <stop offset="0%" stopColor="#4ade80" />
              <stop offset="45%" stopColor="#15803d" />
              <stop offset="100%" stopColor="#052e16" />
            </radialGradient>
            <linearGradient id="crownGrad" x1="0%" y1="0%" x2="100%" y2="100%">
              <stop offset="0%" stopColor="#fde047" />
              <stop offset="100%" stopColor="#16a34a" />
            </linearGradient>
          </defs>
          {/* Coconut body */}
          <ellipse cx="50" cy="56" rx="31" ry="34" fill="url(#cocoGrad)" />
          {/* Glossy highlight */}
          <ellipse cx="38" cy="42" rx="9" ry="15" transform="rotate(-18 38 42)" fill="white" fillOpacity="0.18" />
          {/* Subtle ridges */}
          <path d="M50 23C42 38 41 72 50 89" stroke="#052e16" strokeOpacity="0.28" strokeWidth="2.5" strokeLinecap="round" />
          <path d="M50 23C59 38 60 72 50 89" stroke="#052e16" strokeOpacity="0.22" strokeWidth="2" strokeLinecap="round" />
          {/* Top calyx / crown */}
          <path d="M38 25C43 16 57 16 62 25C56 28 44 28 38 25Z" fill="url(#crownGrad)" />
          {/* Straw / fresh splash accent */}
          <path d="M55 18L67 6" stroke="#fde047" strokeWidth="3" strokeLinecap="round" />
        </svg>
      </motion.div>
    </div>
  );
}

function FloatingBackgroundCoconuts() {
  return (
    <div className="absolute inset-0 overflow-hidden pointer-events-none">
      {FLOATING_COCONUTS.map((item, idx) => (
        <motion.div
          key={idx}
          style={{ left: item.left, top: item.top }}
          animate={{
            y: [0, -22, 0, 14, 0],
            x: [0, 10, -8, 0],
            rotate: [item.rotate, item.rotate + 12, item.rotate - 8, item.rotate],
          }}
          transition={{
            duration: item.duration,
            repeat: Infinity,
            delay: item.delay,
            ease: 'easeInOut',
          }}
          className="absolute opacity-20"
        >
          <svg width={item.size} height={item.size} viewBox="0 0 100 100" fill="none">
            <ellipse cx="50" cy="55" rx="30" ry="34" fill="#22c55e" />
            <ellipse cx="39" cy="42" rx="7" ry="12" transform="rotate(-18 39 42)" fill="white" fillOpacity="0.25" />
          </svg>
        </motion.div>
      ))}
    </div>
  );
}

export const MaintenanceBanner: React.FC = () => {
  const { language, setLanguage, siteData } = useApp();
  const [dismissed, setDismissed] = useState(false);

  const maintenance = siteData.settings.maintenanceBanner;
  if (!maintenance?.enabled) return null;
  if (maintenance.mode !== 'fullpage' && dismissed) return null;

  const title = language === 'te' && maintenance.titleTe ? maintenance.titleTe : maintenance.titleEn;
  const message =
    language === 'te' && maintenance.messageTe ? maintenance.messageTe : maintenance.messageEn;
  const phone = siteData.settings.whatsapp?.phoneNumber || '919989152333';
  const waUrl = `https://wa.me/${phone}?text=${encodeURIComponent(
    '🌴 KSR COCONUTS™ - Inquiry during maintenance'
  )}`;

  if (maintenance.mode === 'fullpage' || maintenance.mode === 'modal') {
    const isModal = maintenance.mode === 'modal';
    return (
      <div
        className={`${
          isModal
            ? 'fixed inset-0 z-[60] bg-black/80 backdrop-blur-xl'
            : 'min-h-screen w-full bg-[#040d07]'
        } text-neutral-100 flex items-center justify-center p-5 sm:p-6 relative overflow-hidden`}
      >
        {/* Ambient background glows */}
        <div className="absolute -top-40 -left-40 w-[460px] h-[460px] bg-emerald-500/15 rounded-full blur-[110px] pointer-events-none" />
        <div className="absolute -bottom-40 -right-40 w-[460px] h-[460px] bg-amber-500/12 rounded-full blur-[110px] pointer-events-none" />

        <FloatingBackgroundCoconuts />

        <motion.div
          initial={{ opacity: 0, scale: 0.92, y: 20 }}
          animate={{ opacity: 1, scale: 1, y: 0 }}
          transition={{ type: 'spring', stiffness: 260, damping: 24 }}
          className="relative z-10 w-full max-w-lg rounded-[32px] bg-gradient-to-b from-[#0d2115]/95 via-[#09160e]/95 to-[#06100a]/95 border border-emerald-400/25 p-7 sm:p-10 shadow-[0_24px_80px_rgba(0,0,0,0.65)] backdrop-blur-2xl text-center overflow-hidden"
        >
          {/* Top shimmer line */}
          <motion.div
            animate={{ x: ['-100%', '200%'] }}
            transition={{ duration: 3.5, repeat: Infinity, ease: 'easeInOut', repeatDelay: 1.5 }}
            className="absolute top-0 left-0 w-1/2 h-[2px] bg-gradient-to-r from-transparent via-emerald-400/70 to-transparent"
          />

          {/* Header bar */}
          <div className="flex items-center justify-between mb-6">
            <div className="inline-flex items-center gap-2 text-xs font-extrabold tracking-widest text-emerald-300">
              <Palmtree className="w-4 h-4 text-emerald-400" />
              <span>KSR COCONUTS™</span>
            </div>

            <div className="flex items-center gap-2">
              <button
                onClick={() => setLanguage(language === 'en' ? 'te' : 'en')}
                className="text-xs px-3 py-1 rounded-full bg-white/5 hover:bg-white/10 text-neutral-200 border border-white/10 transition-colors cursor-pointer"
              >
                {language === 'en' ? 'తెలుగు' : 'English'}
              </button>
              {isModal && maintenance.allowDismiss && (
                <button
                  onClick={() => setDismissed(true)}
                  className="p-1.5 rounded-full bg-white/5 hover:bg-white/15 text-neutral-300 hover:text-white transition-colors cursor-pointer"
                  aria-label="Close maintenance popup"
                >
                  <X className="w-4 h-4" />
                </button>
              )}
            </div>
          </div>

          {/* Animated Coconut Visual */}
          <AnimatedCoconutScene />

          {/* ETA Badge */}
          {maintenance.etaText && (
            <span className="inline-flex items-center gap-1.5 text-[11px] font-bold uppercase tracking-widest px-3.5 py-1.5 rounded-full bg-amber-500/15 text-amber-300 border border-amber-400/30 mb-4">
              <Sparkles className="w-3 h-3" />
              <Clock className="w-3 h-3" />
              <span>{maintenance.etaText}</span>
            </span>
          )}

          <h1 className="text-2xl sm:text-3xl font-extrabold text-white tracking-tight leading-tight">
            {title || 'Website Under Maintenance'}
          </h1>
          <p className="text-sm sm:text-base text-neutral-300/90 mt-3 leading-relaxed max-w-md mx-auto">
            {message}
          </p>

          {/* Animated progress bar */}
          <div className="mt-6 max-w-xs mx-auto">
            <div className="h-1.5 w-full rounded-full bg-white/10 overflow-hidden">
              <motion.div
                animate={{ x: ['-100%', '100%'] }}
                transition={{ duration: 1.8, repeat: Infinity, ease: 'easeInOut' }}
                className="h-full w-1/2 rounded-full bg-gradient-to-r from-emerald-400 via-teal-300 to-amber-300"
              />
            </div>
          </div>

          {/* Action Buttons */}
          <div className="mt-7 flex flex-col sm:flex-row gap-3 justify-center">
            <motion.a
              whileHover={{ scale: 1.03 }}
              whileTap={{ scale: 0.97 }}
              href={waUrl}
              target="_blank"
              rel="noopener noreferrer"
              className="inline-flex items-center justify-center gap-2 px-6 py-3 rounded-2xl bg-gradient-to-r from-emerald-500 to-teal-500 hover:from-emerald-400 hover:to-teal-400 text-white text-sm font-bold shadow-[0_8px_24px_rgba(16,185,129,0.35)] transition-all"
            >
              <MessageSquare className="w-4 h-4" />
              <span>Order on WhatsApp</span>
            </motion.a>
            <motion.a
              whileHover={{ scale: 1.03 }}
              whileTap={{ scale: 0.97 }}
              href={`tel:+${phone}`}
              className="inline-flex items-center justify-center gap-2 px-6 py-3 rounded-2xl bg-white/5 hover:bg-white/10 text-neutral-100 text-sm font-semibold border border-white/15 transition-all"
            >
              <PhoneCall className="w-4 h-4 text-emerald-400" />
              <span>Call Us</span>
            </motion.a>
          </div>
        </motion.div>
      </div>
    );
  }

  return (
    <div className="relative z-50 w-full bg-gradient-to-r from-amber-950 via-[#1f1808] to-amber-950 border-b border-amber-500/30 text-amber-100 px-4 py-2.5">
      <div className="max-w-7xl mx-auto flex flex-wrap items-center justify-between gap-3 text-xs sm:text-sm">
        <div className="flex items-center gap-2.5">
          <Palmtree className="w-4 h-4 text-emerald-400 flex-shrink-0" />
          <div>
            <span className="font-bold text-amber-200 mr-2">{title}:</span>
            <span className="text-amber-100/90">{message}</span>
          </div>
        </div>

        <div className="flex items-center gap-3 ml-auto">
          {maintenance.etaText && (
            <span className="inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full bg-amber-500/20 text-amber-200 text-[11px] font-semibold">
              <Clock className="w-3 h-3" />
              {maintenance.etaText}
            </span>
          )}
          <a
            href={waUrl}
            target="_blank"
            rel="noopener noreferrer"
            className="px-2.5 py-1 rounded-lg bg-emerald-600 hover:bg-emerald-500 text-white text-xs font-semibold transition-colors"
          >
            WhatsApp
          </a>
          {maintenance.allowDismiss && (
            <button
              onClick={() => setDismissed(true)}
              className="p-1 rounded-md text-amber-300 hover:text-white hover:bg-white/10 cursor-pointer"
              aria-label="Dismiss maintenance banner"
            >
              <X className="w-4 h-4" />
            </button>
          )}
        </div>
      </div>
    </div>
  );
};
