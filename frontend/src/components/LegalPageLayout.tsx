'use client';

import React from 'react';
import Link from 'next/link';
import { SubpageLayout } from '@/components/SubpageLayout';
import { ShieldCheck, Phone, Mail, ArrowRight } from 'lucide-react';

export interface LegalSection {
  title: string;
  content: React.ReactNode;
}

interface LegalPageLayoutProps {
  badge: string;
  title: string;
  subtitle: string;
  lastUpdated: string;
  sections: LegalSection[];
  extraContent?: React.ReactNode;
}

const LEGAL_NAV = [
  { label: 'Privacy Policy', href: '/privacy-policy' },
  { label: 'Terms & Conditions', href: '/terms' },
  { label: 'Shipping & Delivery', href: '/shipping-policy' },
  { label: 'Cancellation Policy', href: '/cancellation-policy' },
  { label: 'Refund Policy', href: '/refund-policy' },
  { label: 'Return Policy', href: '/return-policy' },
  { label: 'Account Deletion', href: '/delete-account' },
];

export const LegalPageLayout: React.FC<LegalPageLayoutProps> = ({
  badge,
  title,
  subtitle,
  lastUpdated,
  sections,
  extraContent,
}) => {
  return (
    <SubpageLayout>
      {/* Hero Banner */}
      <section className="bg-[#1B5E20] text-white py-14 sm:py-18 border-b border-[#C89B3C]/25">
        <div className="max-w-4xl mx-auto px-4 sm:px-6 lg:px-8">
          <div className="inline-flex items-center gap-2 px-3.5 py-1.5 rounded-full bg-white/10 border border-[#C89B3C]/40 text-[#E5C16C] text-xs font-bold uppercase tracking-wider mb-5">
            <ShieldCheck className="w-3.5 h-3.5" />
            <span>{badge}</span>
          </div>
          <h1 className="text-3xl sm:text-4xl md:text-5xl font-bold tracking-tight text-white mb-4">
            {title}
          </h1>
          <p className="text-base sm:text-lg text-emerald-100/90 max-w-2xl leading-relaxed">
            {subtitle}
          </p>
          <p className="mt-5 text-xs font-semibold uppercase tracking-widest text-[#E5C16C]">
            Last Updated: {lastUpdated} • KSR Coconuts (ksrcoconuts.online)
          </p>
        </div>
      </section>

      {/* Main Content */}
      <section className="py-12 sm:py-16">
        <div className="max-w-4xl mx-auto px-4 sm:px-6 lg:px-8 space-y-8">
          {extraContent}

          <div className="space-y-6">
            {sections.map((sec, idx) => (
              <article
                key={idx}
                className="bg-card-bg border border-card-border rounded-2xl p-6 sm:p-8 shadow-sm"
              >
                <h2 className="text-lg sm:text-xl font-bold text-[#1B5E20] dark:text-primary-light mb-3 flex items-center gap-2.5">
                  <span className="inline-flex items-center justify-center w-7 h-7 rounded-full bg-cream text-[#1B5E20] dark:text-[#E5C16C] text-xs font-extrabold border border-[#C89B3C]/30">
                    {idx + 1}
                  </span>
                  <span>{sec.title}</span>
                </h2>
                <div className="text-sm sm:text-base text-neutral-700 dark:text-neutral-300 leading-relaxed space-y-3">
                  {sec.content}
                </div>
              </article>
            ))}
          </div>

          {/* Support & Contact Card */}
          <div className="bg-cream border border-[#C89B3C]/30 rounded-2xl p-6 sm:p-8 flex flex-col sm:flex-row items-start sm:items-center justify-between gap-6">
            <div>
              <h3 className="text-lg font-bold text-[#1B5E20] dark:text-white mb-1">
                Need Assistance or Have Questions?
              </h3>
              <p className="text-sm text-neutral-700 dark:text-neutral-300">
                Contact KSR Coconuts support directly for any policy, order, or data inquiries.
              </p>
              <div className="mt-3 flex flex-wrap gap-4 text-sm font-semibold text-[#1B5E20] dark:text-emerald-300">
                <a href="tel:+919989152333" className="inline-flex items-center gap-1.5 hover:underline">
                  <Phone className="w-4 h-4" />
                  <span>+91 99891 52333</span>
                </a>
                <a href="mailto:ksrcoconuts@gmail.com" className="inline-flex items-center gap-1.5 hover:underline">
                  <Mail className="w-4 h-4" />
                  <span>ksrcoconuts@gmail.com</span>
                </a>
              </div>
            </div>
            <Link
              href="/contact"
              className="inline-flex items-center gap-2 px-5 py-3 rounded-full bg-[#1B5E20] hover:bg-[#2E7D32] text-white text-sm font-bold shadow-sm transition-colors flex-shrink-0"
            >
              <span>Contact Support</span>
              <ArrowRight className="w-4 h-4" />
            </Link>
          </div>

          {/* Related Policy Links */}
          <div className="pt-4 border-t border-card-border">
            <h4 className="text-xs font-bold uppercase tracking-widest text-neutral-500 mb-4">
              Other Policies & App Links
            </h4>
            <div className="flex flex-wrap gap-2.5">
              {LEGAL_NAV.map((item) => (
                <Link
                  key={item.href}
                  href={item.href}
                  className="px-4 py-2 rounded-full text-xs font-semibold bg-card-bg border border-card-border hover:border-[#1B5E20]/40 hover:text-[#1B5E20] dark:hover:text-emerald-300 transition-colors shadow-xs"
                >
                  {item.label}
                </Link>
              ))}
            </div>
          </div>
        </div>
      </section>
    </SubpageLayout>
  );
};
