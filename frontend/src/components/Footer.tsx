'use client';

import React, { useState } from 'react';
import Link from 'next/link';
import { motion, AnimatePresence } from 'framer-motion';
import { useApp } from '@/context/AppContext';
import { Mail, Phone, MapPin, Send, QrCode, Sparkles, Code2, Crown, X, ExternalLink } from 'lucide-react';

interface ContributorInfo {
  name: string;
  role: string;
  bio: string;
  badge: string;
  kind?: 'purly' | 'qa';
}

const CONTRIBUTORS: ContributorInfo[] = [
  {
    name: 'K. MANIKANTA',
    role: 'App Developer',
    badge: 'Lead Developer',
    bio: 'Architected & engineered the KSR Coconuts™ Official Android/Flutter App, Admin Command Center, live MongoDB sync, and brand web experience.',
  },
  {
    name: 'B. NAGAMANI SHANKAR',
    role: 'Founder of Purly Edit',
    badge: 'Founder',
    bio: 'Founder & Creative Director of PurlyEdit Studio — leading brand strategy, visual direction, and digital product excellence.',
  },
  {
    name: 'P. KARTHIK',
    role: 'Team Contributor',
    badge: 'PurlyEdit Team',
    bio: 'Core contributor at PurlyEdit Studio supporting product testing, creative assets, and release quality.',
  },
  {
    name: 'DARA SAI VYBHAV ',
    role: 'Team Contributor',
    badge: 'PurlyEdit Team',
    bio: 'Core contributor at PurlyEdit Studio supporting product development, media, and user experience.',
  },
];

export const Footer: React.FC = () => {
  const { t, siteData } = useApp();
  const [email, setEmail] = useState('');
  const [subscribed, setSubscribed] = useState(false);
  const [selectedContributor, setSelectedContributor] = useState<ContributorInfo | null>(null);

  const teamShowcase = siteData.settings.teamShowcase;
  const purlyTitle = teamShowcase?.purlyTitle || 'App Contributors – The Team Behind KSR Coconuts App';
  const purlySubtitle = teamShowcase?.purlySubtitle || 'PURLY EDIT STUDIO';
  const purlyList: ContributorInfo[] =
    teamShowcase?.purlyMembers && teamShowcase.purlyMembers.length > 0
      ? teamShowcase.purlyMembers.map((m) => ({
          name: m.name,
          role: m.role,
          badge: m.badge || 'PurlyEdit Team',
          bio: m.bio || 'Contributor to KSR Coconuts™ Official Mobile App & Platform.',
        }))
      : CONTRIBUTORS;

  const qaHeading = teamShowcase?.qaHeading || 'KSR COCONUTS';
  const qaSubheading = teamShowcase?.qaSubheading || 'APP TESTING & QUALITY ASSURANCE CORE TEAM';
  const qaTagline = teamShowcase?.qaTagline || 'Testing • Innovation • Quality • Reliability';
  const qaMotto = teamShowcase?.qaMotto || 'Every Detail Tested. Every Experience Improved.';
  const qaMembers =
    teamShowcase?.qaMembers && teamShowcase.qaMembers.length > 0
      ? teamShowcase.qaMembers
      : [
          {
            name: 'HEMANTH KRISHNA VARDHAN',
            badge: 'Senior Member',
            role: 'Senior QA & Testing Lead',
            description: 'Leads testing activities, coordinates the testing team, reviews critical bugs and validates application readiness.',
          },
          {
            name: 'N. HARINI',
            badge: 'Core Member',
            role: 'Core QA & Quality Assurance Analyst',
            description: 'Handles feature testing, identifies issues, evaluates app quality and verifies improvements.',
          },
          {
            name: 'N. HARI VENKATESH',
            badge: '',
            role: 'Functional & Regression Testing Analyst',
            description: 'Tests app functionality, checks existing features after updates and reports technical issues.',
          },
          {
            name: 'A. VEENA MADHURI',
            badge: '',
            role: 'UI/UX Testing & Test Documentation Analyst',
            description: 'Evaluates interface usability, checks screen layouts, maintains test observations and documents testing results.',
          },
          {
            name: 'PANDRUVADA KARTHIK',
            badge: '',
            role: 'Bug Detection & User Experience Testing Analyst',
            description: 'Identifies bugs, verifies fixes, tests user journeys and suggests improvements based on app usage.',
          },
        ];

  const handleSubscribe = (e: React.FormEvent) => {
    e.preventDefault();
    if (email.trim()) {
      setSubscribed(true);
      setEmail('');
      setTimeout(() => setSubscribed(false), 5000);
    }
  };

  const navLinks = [
    { name: t.nav.home, href: '/' },
    { name: t.nav.about, href: '/about' },
    { name: t.nav.products, href: '/#products' },
    { name: t.nav.wholesale, href: '/#wholesale' },
    { name: t.nav.delivery, href: '/#delivery' },
    { name: t.nav.gallery, href: '/#gallery' },
    { name: t.nav.faq, href: '/#faq' },
    { name: t.nav.contact, href: '/contact' },
  ];

  const legalLinks = [
    { name: 'Privacy Policy', href: '/privacy-policy' },
    { name: 'Terms & Conditions', href: '/terms' },
    { name: 'Shipping & Delivery', href: '/shipping-policy' },
    { name: 'Cancellation Policy', href: '/cancellation-policy' },
    { name: 'Refund Policy', href: '/refund-policy' },
    { name: 'Return Policy', href: '/return-policy' },
    { name: 'Delete Account', href: '/delete-account' },
  ];

  return (
    <footer className="bg-neutral-950 text-neutral-400 py-16 border-t border-white/5 relative overflow-hidden">
      {/* Decorative vector ring */}
      <div className="absolute bottom-[-100px] left-[-100px] w-[300px] h-[300px] bg-primary/5 rounded-full blur-[80px]" />

      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 relative z-10">
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-12 gap-10 lg:gap-8 mb-12">
          
          {/* Col 1: Brand details (Spans 4 cols) */}
          <div className="lg:col-span-4 flex flex-col gap-6 text-left">
            <a href="#home" className="flex items-center space-x-3 group">
              <div className="relative w-9 h-9 flex items-center justify-center bg-white rounded-full p-0.5 shadow-md border border-white/10 group-hover:scale-105 transition-transform duration-300">
                <img
                  src="/logo.jpg"
                  alt="KSR Coconuts Logo"
                  className="w-full h-full object-contain rounded-full select-none"
                  draggable={false}
                />
              </div>
              <span className="font-poppins text-lg font-bold tracking-wider text-white group-hover:text-primary-light transition-colors duration-300">
                KSR COCONUTS
              </span>
            </a>
            <p className="text-xs sm:text-sm text-neutral-500 leading-relaxed max-w-sm">
              {t.footer.desc}
            </p>
            <div className="flex flex-col gap-2.5 text-xs text-neutral-500">
              <a href="tel:9989152333" className="flex items-center space-x-2 hover:text-primary transition-colors">
                <Phone className="w-4 h-4 text-primary" />
                <span>+91 99891 52333</span>
              </a>
              <a href="mailto:ksrcoconuts@gmail.com" className="flex items-center space-x-2 hover:text-primary transition-colors">
                <Mail className="w-4 h-4 text-primary" />
                <span>ksrcoconuts@gmail.com</span>
              </a>
              <div className="flex items-start space-x-2">
                <MapPin className="w-4 h-4 text-primary flex-shrink-0" />
                <span>Ethakota, East Godavari, AP, India</span>
              </div>
            </div>

            {/* Social & Handle SVG Icons */}
            <div className="flex items-center gap-2.5 pt-1">
              <a
                href="https://wa.me/919989152333"
                target="_blank"
                rel="noopener noreferrer"
                aria-label="WhatsApp"
                title="WhatsApp"
                className="w-9 h-9 rounded-xl bg-neutral-900 border border-white/10 hover:border-emerald-500/60 hover:text-emerald-400 flex items-center justify-center transition-all"
              >
                <svg className="w-4 h-4 fill-current" viewBox="0 0 24 24">
                  <path d="M12.031 2c-5.516 0-9.969 4.453-9.969 9.969 0 1.766.469 3.484 1.344 5l-1.406 5.156 5.281-1.375c1.469.797 3.109 1.219 4.75 1.219 5.516 0 9.969-4.453 9.969-9.969S17.547 2 12.031 2zm5.813 14.125c-.25.703-1.438 1.344-2 1.422-.516.078-1.172.109-1.891-.125-.438-.141-1-.328-1.719-.641-3.016-1.297-4.984-4.344-5.141-4.547-.141-.203-1.234-1.641-1.234-3.125 0-1.484.781-2.219 1.063-2.516.281-.313.609-.391.813-.391.203 0 .406.016.578.016.188 0 .438-.078.688.531.25.609.859 2.094.938 2.25.078.156.125.344.031.547-.109.203-.156.328-.313.5-.156.172-.328.391-.469.516-.156.156-.313.328-.141.641.188.313.813 1.344 1.75 2.172 1.203 1.078 2.219 1.406 2.531 1.563.313.156.5.125.688-.078.188-.219.797-.938 1.016-1.25.203-.313.422-.266.703-.156.281.094 1.797.844 2.109 1 .313.156.516.234.594.359.078.141.078.797-.172 1.5z" />
                </svg>
              </a>
              <a
                href="https://instagram.com/ksrcoconuts"
                target="_blank"
                rel="noopener noreferrer"
                aria-label="Instagram"
                title="Instagram"
                className="w-9 h-9 rounded-xl bg-neutral-900 border border-white/10 hover:border-pink-500/60 hover:text-pink-400 flex items-center justify-center transition-all"
              >
                <svg className="w-4 h-4 fill-none stroke-current stroke-2" viewBox="0 0 24 24" strokeLinecap="round" strokeLinejoin="round">
                  <rect x="2" y="2" width="20" height="20" rx="5" ry="5" />
                  <path d="M16 11.37A4 4 0 1 1 12.63 8 4 4 0 0 1 16 11.37z" />
                  <line x1="17.5" y1="6.5" x2="17.51" y2="6.5" />
                </svg>
              </a>
              <a
                href="https://facebook.com/ksrcoconuts"
                target="_blank"
                rel="noopener noreferrer"
                aria-label="Facebook"
                title="Facebook"
                className="w-9 h-9 rounded-xl bg-neutral-900 border border-white/10 hover:border-blue-500/60 hover:text-blue-400 flex items-center justify-center transition-all"
              >
                <svg className="w-4 h-4 fill-current" viewBox="0 0 24 24">
                  <path d="M9 8h-3v4h3v12h5v-12h3.642l.358-4h-4v-1.667c0-.955.192-1.333 1.115-1.333h2.885v-5h-3.808c-3.596 0-5.192 1.583-5.192 4.615v3.385z" />
                </svg>
              </a>
              <a
                href="https://youtube.com/@ksrcoconuts"
                target="_blank"
                rel="noopener noreferrer"
                aria-label="YouTube"
                title="YouTube"
                className="w-9 h-9 rounded-xl bg-neutral-900 border border-white/10 hover:border-red-500/60 hover:text-red-400 flex items-center justify-center transition-all"
              >
                <svg className="w-4 h-4 fill-current" viewBox="0 0 24 24">
                  <path d="M23.498 6.163c-.272-.997-1.078-1.785-2.093-2.057C19.57 3.545 12 3.545 12 3.545s-7.57 0-9.405.561C1.58 4.378.774 5.166.502 6.163.003 7.993 0 12 0 12s.003 4.007.502 5.837c.272.997 1.078 1.785 2.093 2.057 1.835.561 9.405.561 9.405.561s7.57 0 9.405-.561c1.015-.272 1.821-1.06 2.093-2.057.499-1.83.502-5.837.502-5.837s-.003-4.007-.502-5.837zM9.545 15.568V8.432L15.818 12l-6.273 3.568z" />
                </svg>
              </a>
              <a
                href="mailto:ksrcoconuts@gmail.com"
                aria-label="Email KSR Coconuts"
                title="Email Support"
                className="w-9 h-9 rounded-xl bg-neutral-900 border border-white/10 hover:border-primary/60 hover:text-primary-light flex items-center justify-center transition-all"
              >
                <Mail className="w-4 h-4" />
              </a>
            </div>
          </div>

          {/* Col 2: Navigation Links (Spans 2 cols) */}
          <div className="lg:col-span-2 text-left">
            <h4 className="text-white text-xs font-bold uppercase tracking-widest font-poppins mb-6">
              {t.footer.quickLinks}
            </h4>
            <ul className="space-y-3 text-xs">
              {navLinks.map((link) => (
                <li key={link.href}>
                  <Link href={link.href} className="hover:text-primary transition-colors">
                    {link.name}
                  </Link>
                </li>
              ))}
            </ul>
          </div>

          {/* Col 3: Legal & Policies (Spans 2 cols) */}
          <div className="lg:col-span-2 text-left">
            <h4 className="text-white text-xs font-bold uppercase tracking-widest font-poppins mb-6">
              Legal & Policies
            </h4>
            <ul className="space-y-3 text-xs">
              {legalLinks.map((link) => (
                <li key={link.href}>
                  <Link href={link.href} className="hover:text-primary transition-colors">
                    {link.name}
                  </Link>
                </li>
              ))}
            </ul>
          </div>

          {/* Col 4: Newsletter & QR Code (Spans 4 cols) */}
          <div className="lg:col-span-4 flex flex-col gap-6 text-left">
            <div>
              <h4 className="text-white text-xs font-bold uppercase tracking-widest font-poppins mb-4">
                {t.footer.newsletter}
              </h4>
              <form onSubmit={handleSubscribe} className="flex gap-2">
                <input
                  type="email"
                  required
                  placeholder={t.footer.newsletterPlaceholder}
                  value={email}
                  onChange={(e) => setEmail(e.target.value)}
                  className="flex-1 bg-neutral-900 border border-neutral-800 rounded-xl px-3.5 py-2.5 text-xs text-white focus:outline-none focus:border-primary"
                />
                <button
                  type="submit"
                  className="px-4 py-2.5 rounded-xl bg-primary hover:bg-primary-dark text-white shadow-md transition-all flex items-center justify-center"
                >
                  <Send className="w-4 h-4" />
                </button>
              </form>
              {subscribed && (
                <div className="text-[10px] text-emerald-500 font-semibold mt-2">
                  Subscribed successfully! Thank you.
                </div>
              )}
            </div>

            {/* Google Play Store Availability Badge */}
            <a
              href="https://play.google.com/store"
              target="_blank"
              rel="noopener noreferrer"
              className="flex items-center gap-3.5 bg-neutral-900/90 hover:bg-neutral-900 border border-white/10 hover:border-emerald-500/40 px-4 py-3 rounded-2xl transition-all group"
            >
              <svg className="w-7 h-7 flex-shrink-0" viewBox="0 0 24 24" fill="none">
                <path d="M3.609 1.814L13.792 12 3.61 22.186a1.75 1.75 0 0 1-.61-1.335V3.149c0-.517.224-.998.609-1.335z" fill="#32BBFF" />
                <path d="M17.207 8.585L13.792 12l3.415 3.415 3.854-2.189c.73-.414.73-1.438 0-1.852l-3.854-2.189z" fill="#FFCE00" />
                <path d="M3.609 22.186L13.792 12l3.415 3.415-11.98 6.803a1.73 1.73 0 0 1-1.618-.032z" fill="#F14336" />
                <path d="M3.609 1.814a1.73 1.73 0 0 1 1.618-.032l11.98 6.803L13.792 12 3.609 1.814z" fill="#00F076" />
              </svg>
              <div className="leading-tight">
                <div className="text-[9px] font-bold uppercase tracking-widest text-neutral-400">
                  Available on
                </div>
                <div className="text-sm font-bold text-white group-hover:text-emerald-400 transition-colors">
                  Google Play
                </div>
                <div className="text-[10px] text-neutral-500">
                  KSR Coconuts Official Android App
                </div>
              </div>
            </a>

            {/* QR Code and verified program */}
            <div className="flex items-center gap-4 bg-white/5 p-4 rounded-2xl border border-white/5">
              <div className="bg-white p-1 rounded-xl flex-shrink-0">
                {/* SVG vector mockup QR code */}
                <svg className="w-12 h-12 text-black" viewBox="0 0 100 100" fill="none">
                  {/* Outer border/anchor points */}
                  <rect x="10" y="10" width="25" height="25" stroke="currentColor" strokeWidth="6" />
                  <rect x="17" y="17" width="11" height="11" fill="currentColor" />
                  <rect x="65" y="10" width="25" height="25" stroke="currentColor" strokeWidth="6" />
                  <rect x="72" y="17" width="11" height="11" fill="currentColor" />
                  <rect x="10" y="65" width="25" height="25" stroke="currentColor" strokeWidth="6" />
                  <rect x="17" y="72" width="11" height="11" fill="currentColor" />
                  {/* Random pixels */}
                  <rect x="45" y="15" width="8" height="8" fill="currentColor" />
                  <rect x="55" y="25" width="8" height="8" fill="currentColor" />
                  <rect x="40" y="45" width="8" height="8" fill="currentColor" />
                  <rect x="50" y="55" width="8" height="8" fill="currentColor" />
                  <rect x="65" y="45" width="8" height="8" fill="currentColor" />
                  <rect x="75" y="65" width="8" height="8" fill="currentColor" />
                  <rect x="45" y="75" width="8" height="8" fill="currentColor" />
                </svg>
              </div>
              <div>
                <div className="text-[10px] font-bold text-white uppercase tracking-wider font-poppins flex items-center space-x-1">
                  <QrCode className="w-3.5 h-3.5 text-primary-light" />
                  <span>Trace Batch Origin</span>
                </div>
                <p className="text-[9px] text-neutral-500 font-inter mt-1 leading-normal">
                  Scan to trace soil certificates, exact harvest dates, and logistics temperature logs.
                </p>
              </div>
            </div>
          </div>

        </div>

        {/* Bottom copyright & payments */}
        <div className="pt-8 border-t border-[#1b3f27]/30 flex flex-col md:flex-row items-center justify-between gap-6 text-xs text-neutral-500">
          <div className="font-medium tracking-wide">
            © {new Date().getFullYear()} KSR COCONUTS. {t.footer.rights}
          </div>

          {/* Payment channels badges */}
          <div className="flex flex-wrap items-center justify-center gap-3">
            <span className="text-[10px] font-bold uppercase tracking-widest text-neutral-500 font-poppins">
              Accepted Payments:
            </span>
            <div className="flex items-center space-x-2 bg-neutral-900/60 border border-white/5 px-3 py-1 rounded-full text-[9px] font-bold text-neutral-300 font-poppins shadow-sm">
              <svg className="h-2.5 w-auto text-neutral-200 fill-current" viewBox="0 0 24 8" fill="none" xmlns="http://www.w3.org/2000/svg">
                <path d="M8.8 0L6 7.6H4.2L2.5 1.6C2.4 1.1 2.2 0.9 1.7 0.6C1.2 0.3 0.4 0.1 0 0H3.1C3.5 0 3.8 0.3 3.9 0.7L4.9 5.8L6.8 0H8.8ZM12.7 5.1C12.7 3.3 10.3 3.2 10.3 2.3C10.3 2 10.6 1.7 11.2 1.6C11.5 1.6 12.3 1.5 12.8 1.8L13.1 0.3C12.6 0.1 11.9 0 11 0C9.3 0 8.1 0.9 8.1 2.2C8.1 4.1 10.6 4.2 10.6 5.1C10.6 5.4 10.3 5.7 9.7 5.8C9.2 5.8 8.4 5.6 7.9 5.3L7.6 6.8C8.1 7.1 9 7.3 9.8 7.3C11.7 7.3 12.7 6.4 12.7 5.1ZM17 7.6L18.6 0H16.9L15.3 7.6H17ZM24 0.2C23.6 0 23.1 0 22.7 0C21.4 0 20.5 0.7 20.5 2C20.5 3.3 21.6 3.4 21.6 4.3C21.6 4.6 21.3 4.9 20.7 4.9C20.1 4.9 19.3 4.6 18.9 4.3L18.6 5.8C19.1 6.1 20 6.3 20.8 6.3C22.1 6.3 23 5.6 23 4.3C23 3 21.9 2.9 21.9 2C21.9 1.7 22.2 1.4 22.8 1.4C23.2 1.4 23.8 1.5 24.2 1.7L24 0.2Z" />
              </svg>
            </div>
            <div className="bg-neutral-900/60 border border-white/5 px-3 py-1 rounded-full text-[9px] font-bold text-neutral-300 font-poppins shadow-sm">
              RUPAY
            </div>
            <div className="bg-neutral-900/60 border border-white/5 px-3 py-1 rounded-full text-[9px] font-bold text-neutral-300 font-poppins shadow-sm">
              GPAY
            </div>
            <div className="bg-neutral-900/60 border border-white/5 px-3 py-1 rounded-full text-[9px] font-bold text-neutral-300 font-poppins shadow-sm">
              PHONEPE
            </div>
            <div className="flex items-center space-x-1.5 bg-neutral-900/60 border border-[#1b3f27]/40 px-3 py-1 rounded-full text-[9px] font-bold text-[#81c784] font-poppins shadow-sm">
              <svg className="h-2.5 w-auto fill-current" viewBox="0 0 35 12" fill="none" xmlns="http://www.w3.org/2000/svg">
                <path d="M8.2 0.2H10.1L8.1 7.2C7.8 8.1 7.4 8.7 6.9 9.1C6.4 9.5 5.8 9.7 4.9 9.7H2.8L3.7 6.7H5.2C5.6 6.7 5.9 6.6 6.1 6.3C6.3 6.0 6.4 5.6 6.5 5.1L8.2 0.2ZM14.1 0.2C14.7 0.2 15.2 0.3 15.6 0.6C16.0 0.9 16.2 1.2 16.3 1.7C16.4 2.1 16.3 2.6 16.1 3.1C15.8 4.0 15.4 4.7 14.8 5.3C14.2 5.9 13.5 6.2 12.7 6.2H10.7L9.3 11H7.2L10.7 0.2H14.1ZM13.4 3.7C13.6 3.7 13.8 3.6 13.9 3.5C14.0 3.3 14.1 3.1 14.2 2.8C14.3 2.5 14.2 2.3 14.1 2.1C14.0 2.0 13.8 1.9 13.5 1.9H12.3L11.8 3.7H13.4ZM18.2 0.2H20.3L17.2 11H15.1L18.2 0.2Z" />
              </svg>
            </div>
          </div>
        </div>

        {/* PurlyEdit App Contributors Section */}
        <motion.div
          initial={{ opacity: 0, y: 24 }}
          whileInView={{ opacity: 1, y: 0 }}
          viewport={{ once: true, amount: 0.2 }}
          transition={{ duration: 0.55, ease: 'easeOut' }}
          className="relative mt-8 p-6 rounded-2xl bg-[#141416] border border-[#2A2A2F] hover:border-rose-500/40 transition-colors duration-300 shadow-[0_14px_38px_rgba(225,29,72,0.14)] overflow-hidden group"
        >
          {/* Ambient Crimson Hover Glow */}
          <div className="pointer-events-none absolute -top-24 -right-24 w-64 h-64 rounded-full bg-rose-500/15 blur-3xl opacity-60 group-hover:opacity-100 transition-opacity duration-500" />

          <div className="relative flex flex-col md:flex-row md:items-center justify-between gap-4">
            <div>
              <div className="inline-flex items-center gap-1.5 text-[10px] font-extrabold uppercase tracking-[0.18em] text-rose-500">
                <Sparkles className="w-3 h-3 animate-pulse" />
                <span>{purlySubtitle}</span>
              </div>
              <h3 className="text-sm sm:text-base font-extrabold text-white mt-1">
                {purlyTitle}
              </h3>
              <p className="text-[11px] text-neutral-400 mt-0.5">
                Tap any contributor card to view their role &amp; PurlyEdit Studio profile.
              </p>
            </div>

            {purlyList[0] && (
              <motion.button
                type="button"
                whileHover={{ y: -3, scale: 1.03 }}
                whileTap={{ scale: 0.97 }}
                onClick={() => setSelectedContributor(purlyList[0])}
                className="px-4 py-2.5 rounded-xl bg-gradient-to-r from-rose-500/20 to-rose-600/10 border border-rose-500/45 hover:border-rose-400 hover:shadow-[0_0_24px_rgba(225,29,72,0.35)] flex items-center gap-3 w-fit cursor-pointer transition-all text-left"
              >
                <div className="w-8 h-8 rounded-lg bg-rose-500/20 border border-rose-500/40 flex items-center justify-center text-rose-400">
                  <Code2 className="w-4 h-4" />
                </div>
                <div>
                  <div className="text-xs font-extrabold text-white tracking-wide flex items-center gap-1.5">
                    <span>{purlyList[0].name}</span>
                    <span className="w-1.5 h-1.5 rounded-full bg-rose-500 animate-ping" />
                  </div>
                  <div className="text-[10px] font-bold text-rose-400 uppercase tracking-wider">
                    {purlyList[0].role}
                  </div>
                </div>
              </motion.button>
            )}
          </div>

          <div className="relative mt-5 pt-4 border-t border-white/10">
            <div className="text-[10px] font-extrabold uppercase tracking-[0.18em] text-neutral-400 mb-3">
              TEAM
            </div>
            <div className="flex flex-wrap gap-3">
              {purlyList.slice(1).map((member, idx) => (
                <motion.button
                  key={`${member.name}-${idx}`}
                  type="button"
                  whileHover={{ y: -3, scale: 1.03 }}
                  whileTap={{ scale: 0.97 }}
                  onClick={() => setSelectedContributor(member)}
                  className={
                    idx === 0
                      ? 'px-3.5 py-2 rounded-xl bg-rose-500/15 border border-rose-500/40 hover:border-rose-400 hover:shadow-[0_0_20px_rgba(225,29,72,0.3)] cursor-pointer transition-all text-left flex items-center gap-2.5'
                      : 'px-3.5 py-2 rounded-xl bg-white/5 hover:bg-rose-500/10 border border-white/10 hover:border-rose-500/40 hover:shadow-[0_0_16px_rgba(225,29,72,0.2)] cursor-pointer transition-all flex items-center gap-2'
                  }
                >
                  {idx === 0 ? (
                    <Crown className="w-4 h-4 text-rose-400 shrink-0" />
                  ) : (
                    <span className="w-1.5 h-1.5 rounded-full bg-rose-400" />
                  )}
                  <div className="text-left">
                    <div className="text-xs font-bold text-white">{member.name}</div>
                    {idx === 0 && member.role && (
                      <div className="text-[9.5px] font-extrabold text-rose-400 uppercase tracking-wider">
                        {member.role}
                      </div>
                    )}
                  </div>
                </motion.button>
              ))}
            </div>
          </div>
        </motion.div>

        {/* App Testing & Quality Assurance Core Team */}
        <motion.div
          initial={{ opacity: 0, y: 24 }}
          whileInView={{ opacity: 1, y: 0 }}
          viewport={{ once: true, amount: 0.15 }}
          transition={{ duration: 0.55, ease: 'easeOut' }}
          className="mt-6 p-6 rounded-2xl bg-[#0b1911] border border-emerald-500/20 shadow-[0_12px_32px_rgba(16,185,129,0.08)]"
        >
          <div className="flex flex-col md:flex-row md:items-center justify-between gap-3">
            <div>
              <span className="inline-block px-2.5 py-0.5 rounded-full bg-emerald-500/15 border border-emerald-500/30 text-[10px] font-extrabold uppercase tracking-[0.16em] text-emerald-400">
                {qaHeading}
              </span>
              <h3 className="text-sm sm:text-base font-extrabold text-white mt-1.5">
                {qaSubheading}
              </h3>
              <div className="text-xs font-semibold text-emerald-400 mt-0.5">
                {qaTagline}
              </div>
            </div>
            <div className="px-3.5 py-2 rounded-xl bg-emerald-500/10 border border-emerald-500/25 text-xs italic text-neutral-200">
              Team motto: &ldquo;{qaMotto}&rdquo;
            </div>
          </div>

          <div className="mt-5 grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-3.5">
            {qaMembers.map((qa, idx) => (
              <motion.div
                key={`${qa.name}-${idx}`}
                whileHover={{ y: -3 }}
                onClick={() =>
                  setSelectedContributor({
                    name: qa.name,
                    role: qa.role,
                    badge: qa.badge || 'QA Core Team',
                    bio: qa.description,
                    kind: 'qa',
                  })
                }
                className="p-4 rounded-xl bg-black/30 border border-white/10 hover:border-emerald-500/40 transition-all cursor-pointer"
              >
                <div className="flex items-center justify-between gap-2">
                  <span className="text-xs font-extrabold text-white">
                    {idx + 1}. {qa.name}
                  </span>
                  {qa.badge && (
                    <span className="text-[10px] px-2 py-0.5 rounded-full bg-emerald-500/15 text-emerald-300 border border-emerald-500/30 font-bold shrink-0">
                      {qa.badge}
                    </span>
                  )}
                </div>
                <div className="text-[11px] font-bold text-emerald-400 mt-1">{qa.role}</div>
                <p className="text-xs text-neutral-400 mt-1.5 leading-relaxed">
                  {qa.description}
                </p>
              </motion.div>
            ))}
          </div>
        </motion.div>

        {/* Interactive PurlyEdit Contributor Popup */}
        <AnimatePresence>
          {selectedContributor && (
            <motion.div
              initial={{ opacity: 0 }}
              animate={{ opacity: 1 }}
              exit={{ opacity: 0 }}
              onClick={() => setSelectedContributor(null)}
              className="fixed inset-0 z-[80] bg-black/75 backdrop-blur-sm flex items-center justify-center p-4"
            >
              <motion.div
                initial={{ opacity: 0, scale: 0.88, y: 16 }}
                animate={{ opacity: 1, scale: 1, y: 0 }}
                exit={{ opacity: 0, scale: 0.92, y: 10 }}
                transition={{ type: 'spring', damping: 24, stiffness: 300 }}
                onClick={(e) => e.stopPropagation()}
                className={`w-full max-w-md rounded-3xl border p-6 text-white relative overflow-hidden ${
                  selectedContributor.kind === 'qa'
                    ? 'bg-[#0b1911] border-emerald-500/35 shadow-[0_20px_60px_rgba(16,185,129,0.22)]'
                    : 'bg-[#141416] border-[#2A2A2F] shadow-[0_20px_60px_rgba(225,29,72,0.28)]'
                }`}
              >
                <div
                  className={`pointer-events-none absolute -top-16 -right-16 w-48 h-48 rounded-full blur-3xl ${
                    selectedContributor.kind === 'qa' ? 'bg-emerald-500/20' : 'bg-rose-500/20'
                  }`}
                />

                <div className="relative flex items-start justify-between gap-3">
                  <div>
                    <span
                      className={`inline-flex items-center gap-1.5 px-2.5 py-0.5 rounded-full text-[10px] font-extrabold uppercase tracking-wider ${
                        selectedContributor.kind === 'qa'
                          ? 'bg-emerald-500/15 border border-emerald-500/35 text-emerald-400'
                          : 'bg-rose-500/15 border border-rose-500/35 text-rose-400'
                      }`}
                    >
                      <Sparkles className="w-3 h-3" />
                      {selectedContributor.badge}
                    </span>
                    <h4 className="text-xl font-extrabold text-white mt-2">
                      {selectedContributor.name}
                    </h4>
                    <div
                      className={`text-xs font-bold uppercase tracking-wider mt-0.5 ${
                        selectedContributor.kind === 'qa' ? 'text-emerald-400' : 'text-rose-400'
                      }`}
                    >
                      {selectedContributor.role}
                    </div>
                  </div>
                  <button
                    type="button"
                    onClick={() => setSelectedContributor(null)}
                    className="p-1.5 rounded-xl bg-white/5 hover:bg-white/10 text-neutral-400 hover:text-white cursor-pointer"
                    aria-label="Close popup"
                  >
                    <X className="w-4 h-4" />
                  </button>
                </div>

                <p className="relative mt-4 text-sm text-neutral-300 leading-relaxed">
                  {selectedContributor.bio}
                </p>

                {selectedContributor.kind === 'qa' ? (
                  <div className="relative mt-5 p-3.5 rounded-2xl bg-black/40 border border-emerald-500/20 flex items-center justify-between">
                    <div className="flex items-center gap-3">
                      <div className="w-9 h-9 rounded-xl bg-emerald-500/15 border border-emerald-500/30 flex items-center justify-center shrink-0">
                        <svg viewBox="0 0 24 24" className="w-5 h-5" aria-hidden="true">
                          <path fill="#4285F4" d="M3.61 1.814L13.793 12 3.61 22.186a1.75 1.75 0 0 1-.61-1.34V3.154c0-.517.224-.998.61-1.34z" />
                          <path fill="#34A853" d="M17.204 8.589L13.793 12l3.411 3.411 3.845-2.192c.868-.495.868-1.943 0-2.438l-3.845-2.192z" />
                          <path fill="#FBBC05" d="M3.61 22.186L13.793 12l3.411 3.411-11.908 6.79c-.645.368-1.298.268-1.686-.015z" />
                          <path fill="#EA4335" d="M17.204 8.589L5.296 1.799C4.908 1.516 4.255 1.416 3.61 1.814L13.793 12l3.411-3.411z" />
                        </svg>
                      </div>
                      <div>
                        <div className="text-xs font-extrabold text-white">
                          Google Play Support
                        </div>
                        <div className="text-[11px] text-neutral-400">
                          KSR Coconuts™ Official App QA
                        </div>
                      </div>
                    </div>
                    <a
                      href="https://play.google.com/store/apps/details?id=com.ksrcoconuts.app"
                      target="_blank"
                      rel="noopener noreferrer"
                      className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-xl bg-emerald-600 hover:bg-emerald-500 text-xs font-bold text-white transition-colors"
                    >
                      <span>Play Store</span>
                      <ExternalLink className="w-3.5 h-3.5" />
                    </a>
                  </div>
                ) : (
                  <div className="relative mt-5 p-3.5 rounded-2xl bg-black/40 border border-white/5 flex items-center justify-between">
                    <div>
                      <div className="text-xs font-extrabold text-white">
                        Purly<span className="text-rose-500">Edit</span> Studio
                      </div>
                      <div className="text-[11px] text-neutral-400">
                        Web, Mobile Apps, Video &amp; Brand Craft
                      </div>
                    </div>
                    <a
                      href="https://wa.me/919989152333?text=Hello%20PurlyEdit%20Studio!"
                      target="_blank"
                      rel="noopener noreferrer"
                      className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-xl bg-rose-600 hover:bg-rose-500 text-xs font-bold text-white transition-colors"
                    >
                      <span>Connect</span>
                      <ExternalLink className="w-3.5 h-3.5" />
                    </a>
                  </div>
                )}
              </motion.div>
            </motion.div>
          )}
        </AnimatePresence>

        {/* Agency Credit & Official Branding Bar */}
        <div className="mt-6 pt-5 border-t border-white/5 flex flex-col sm:flex-row items-center justify-between gap-3 text-[11px] text-neutral-500">
          <div className="text-center sm:text-left">
            <span className="text-neutral-400 font-semibold">KSR Coconuts™</span> — Official Brand Website & Mobile App Developed by{' '}
            <span className="font-bold text-white">Purly</span>
            <span className="font-bold text-red-500">Edit</span>{' '}
            <span className="text-neutral-400 font-semibold">Agency</span>
          </div>
          <div className="flex items-center gap-2 text-center sm:text-right">
            <span>Designed by</span>
            <span className="px-2.5 py-0.5 rounded-full bg-neutral-900 border border-white/10 text-neutral-300 font-bold tracking-wide">
              Purly<span className="text-red-500">Edit</span> Agency • K. Durga Manikanta
            </span>
          </div>
        </div>

      </div>
    </footer>
  );
};
