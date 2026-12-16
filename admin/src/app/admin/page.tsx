'use client';

import React, { useEffect, useState, useCallback } from 'react';
import Link from 'next/link';
import {
  Package,
  Truck,
  Image as ImageIcon,
  MessageSquare,
  Database,
  Sparkles,
  AlertTriangle,
  CheckCircle2,
  ArrowRight,
} from 'lucide-react';

interface Counts {
  products: number;
  delivery: number;
  gallery: number;
  reviews: number;
  faqs: number;
  inquiries: number;
  newInquiries: number;
}

export default function AdminOverviewPage() {
  const [counts, setCounts] = useState<Counts | null>(null);
  const [mongoConfigured, setMongoConfigured] = useState<boolean>(true);
  const [error, setError] = useState<string>('');
  const [seeding, setSeeding] = useState(false);
  const [seedMessage, setSeedMessage] = useState('');

  const loadOverview = useCallback(async () => {
    setError('');
    try {
      const meRes = await fetch('/api/admin/auth/me');
      const meData = await meRes.json();
      setMongoConfigured(Boolean(meData.mongoConfigured));
      if (!meData.mongoConfigured) return;

      const [p, d, g, r, f, i] = await Promise.all([
        fetch('/api/admin/products').then((res) => res.json()),
        fetch('/api/admin/delivery').then((res) => res.json()),
        fetch('/api/admin/gallery').then((res) => res.json()),
        fetch('/api/admin/reviews').then((res) => res.json()),
        fetch('/api/admin/faqs').then((res) => res.json()),
        fetch('/api/admin/inquiries').then((res) => res.json()),
      ]);

      if (p.error) {
        setError(p.error);
        return;
      }

      const inqList = i.items || [];
      setCounts({
        products: (p.items || []).length,
        delivery: (d.items || []).length,
        gallery: (g.items || []).length,
        reviews: (r.items || []).length,
        faqs: (f.items || []).length,
        inquiries: inqList.length,
        newInquiries: inqList.filter((item: { status: string }) => item.status === 'new').length,
      });
    } catch {
      setError('Failed to load dashboard data.');
    }
  }, []);

  useEffect(() => {
    loadOverview();
  }, [loadOverview]);

  const handleSeed = async () => {
    setSeeding(true);
    setSeedMessage('');
    setError('');
    try {
      const res = await fetch('/api/admin/seed', { method: 'POST' });
      const data = await res.json();
      if (!res.ok) {
        setError(data.error || 'Seed failed');
        return;
      }
      const entries = Object.entries(data.seeded || {});
      if (entries.length === 0) {
        setSeedMessage('All collections already contain data.');
      } else {
        setSeedMessage(
          `Seeded: ${entries.map(([k, v]) => `${k} (${v})`).join(', ')}`
        );
      }
      await loadOverview();
    } catch {
      setError('Failed to seed database.');
    } finally {
      setSeeding(false);
    }
  };

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
        <div>
          <h1 className="text-2xl font-bold text-white">Dashboard Overview</h1>
          <p className="text-sm text-neutral-400 mt-1">
            Manage your KSR Coconuts storefront, pricing, delivery zones, and inquiries.
          </p>
        </div>

        <button
          onClick={handleSeed}
          disabled={seeding || !mongoConfigured}
          className="inline-flex items-center gap-2 px-4 py-2.5 rounded-xl bg-emerald-600 hover:bg-emerald-500 text-white text-sm font-semibold transition-colors cursor-pointer disabled:opacity-50"
        >
          <Sparkles className="w-4 h-4" />
          <span>{seeding ? 'Seeding...' : 'Seed Initial Storefront Data'}</span>
        </button>
      </div>

      {!mongoConfigured && (
        <div className="p-4 rounded-2xl bg-amber-500/10 border border-amber-500/30 text-amber-200 flex items-start gap-3">
          <AlertTriangle className="w-5 h-5 text-amber-400 flex-shrink-0 mt-0.5" />
          <div className="text-sm">
            <div className="font-semibold">MongoDB is not configured yet</div>
            <p className="text-amber-200/80 mt-1">
              Add <code className="px-1.5 py-0.5 rounded bg-black/40">MONGODB_URI</code> to{' '}
              <code className="px-1.5 py-0.5 rounded bg-black/40">.env.local</code> and restart
              the server to enable database persistence. The public storefront continues to use
              built-in defaults until then.
            </p>
          </div>
        </div>
      )}

      {error && (
        <div className="p-4 rounded-2xl bg-red-500/10 border border-red-500/30 text-red-300 text-sm">
          {error}
        </div>
      )}

      {seedMessage && (
        <div className="p-4 rounded-2xl bg-emerald-500/10 border border-emerald-500/30 text-emerald-300 text-sm flex items-center gap-2">
          <CheckCircle2 className="w-4 h-4 flex-shrink-0" />
          <span>{seedMessage}</span>
        </div>
      )}

      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
        {[
          {
            label: 'Products',
            value: counts?.products ?? '—',
            href: '/admin/products',
            icon: Package,
          },
          {
            label: 'Delivery Zones',
            value: counts?.delivery ?? '—',
            href: '/admin/delivery',
            icon: Truck,
          },
          {
            label: 'Gallery Photos',
            value: counts?.gallery ?? '—',
            href: '/admin/gallery',
            icon: ImageIcon,
          },
          {
            label: 'New Inquiries',
            value: counts ? `${counts.newInquiries} / ${counts.inquiries}` : '—',
            href: '/admin/inquiries',
            icon: MessageSquare,
          },
        ].map((card) => {
          const Icon = card.icon;
          return (
            <Link
              key={card.label}
              href={card.href}
              className="p-5 rounded-2xl bg-[#0b1911] border border-emerald-500/15 hover:border-emerald-500/40 transition-colors group"
            >
              <div className="flex items-center justify-between">
                <span className="text-xs font-semibold uppercase tracking-wider text-neutral-400">
                  {card.label}
                </span>
                <Icon className="w-4 h-4 text-emerald-400" />
              </div>
              <div className="text-3xl font-bold text-white mt-3">{card.value}</div>
              <div className="mt-3 text-xs text-emerald-400 flex items-center gap-1 group-hover:gap-2 transition-all">
                <span>Manage</span>
                <ArrowRight className="w-3.5 h-3.5" />
              </div>
            </Link>
          );
        })}
      </div>

      <div className="p-6 rounded-2xl bg-[#0b1911] border border-emerald-500/15 flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
        <div className="flex items-start gap-3">
          <Database className="w-5 h-5 text-emerald-400 mt-0.5" />
          <div>
            <h2 className="text-base font-semibold text-white">
              Site Controls, Reviews &amp; FAQs
            </h2>
            <p className="text-sm text-neutral-400 mt-0.5">
              Toggle Launch Countdown, edit the Announcement popup, update WhatsApp number, and
              manage Reviews ({counts?.reviews ?? 0}) &amp; FAQs ({counts?.faqs ?? 0}).
            </p>
          </div>
        </div>
        <Link
          href="/admin/content"
          className="px-4 py-2 rounded-xl bg-white/5 hover:bg-white/10 text-sm font-medium text-white border border-white/10 whitespace-nowrap text-center"
        >
          Open Site &amp; Content
        </Link>
      </div>
    </div>
  );
}
