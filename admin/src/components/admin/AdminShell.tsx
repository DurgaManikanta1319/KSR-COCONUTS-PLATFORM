'use client';

import React, { useEffect, useState } from 'react';
import Link from 'next/link';
import { usePathname } from 'next/navigation';
import {
  LayoutDashboard,
  Package,
  Truck,
  Image as ImageIcon,
  SlidersHorizontal,
  MessageSquare,
  Wrench,
  Sparkles,
  Receipt,
  QrCode,
  BarChart3,
  LogOut,
  
  Menu,
  X,
  ExternalLink,
  Palmtree,
  ShoppingBag,
  IndianRupee,
  Boxes,
  Users,
  Megaphone,
  Bell,
  FileSpreadsheet,
  ShieldCheck,
  Activity,
  UserCheck,
  MessagesSquare,
  ClipboardList,
  Inbox,
} from 'lucide-react';

const NAV_ITEMS = [
  { href: '/admin', label: 'Dashboard', icon: LayoutDashboard },
  { href: '/admin/orders', label: 'Orders', icon: ShoppingBag },
  { href: '/admin/dispatch', label: 'Harvest Dispatch', icon: ClipboardList },
  { href: '/admin/products', label: 'Products', icon: Package },
  { href: '/admin/pricing', label: 'Pricing', icon: IndianRupee },
  { href: '/admin/inventory', label: 'Inventory', icon: Boxes },
  { href: '/admin/customers', label: 'Customers', icon: Users },
  { href: '/admin/delivery', label: 'Delivery Zones', icon: Truck },
  { href: '/admin/marketing', label: 'Marketing', icon: Megaphone },
  { href: '/admin/messages', label: 'Message Library', icon: MessagesSquare },
  { href: '/admin/notifications', label: 'Notifications & Alerts', icon: Bell },
  { href: '/admin/festivals', label: 'Festivals & Banners', icon: Sparkles },
  { href: '/admin/gallery', label: 'Gallery', icon: ImageIcon },
  { href: '/admin/invoices', label: 'Invoices & Bills', icon: Receipt },
  { href: '/admin/payments', label: 'UPI Payments', icon: QrCode },
  { href: '/admin/reports', label: 'Reports & Finance', icon: FileSpreadsheet },
  { href: '/admin/traffic', label: 'Traffic & Logins', icon: UserCheck },
  { href: '/admin/monitoring', label: 'Monitoring', icon: Activity },
  { href: '/admin/analytics', label: 'Analytics', icon: BarChart3 },
  { href: '/admin/content', label: 'Site & Content', icon: SlidersHorizontal },
  { href: '/admin/inquiries', label: 'Enquiries & Support', icon: MessageSquare },
  { href: '/admin/feedback', label: 'App Feedback Inbox', icon: Inbox },
  { href: '/admin/maintenance', label: 'Maintenance & Timings', icon: Wrench },
  { href: '/admin/security', label: 'Admin Security', icon: ShieldCheck },
];

export function AdminShell({
  children,
  adminEmail,
}: {
  children: React.ReactNode;
  adminEmail: string;
}) {
  const pathname = usePathname();
  const [sidebarOpen, setSidebarOpen] = useState(false);
  const [loggingOut, setLoggingOut] = useState(false);

  useEffect(() => {
    if (typeof EventSource === 'undefined') return;
    const es = new EventSource('/api/public/events');
    const handleEvent = (ev: MessageEvent) => {
      try {
        const detail = JSON.parse(ev.data);
        window.dispatchEvent(new CustomEvent('ksr:sync', { detail }));
      } catch {
        // Ignore malformed event
      }
    };
    es.addEventListener('site_updated', handleEvent);
    es.addEventListener('admin_updated', handleEvent);
    return () => {
      es.close();
    };
  }, []);

  const handleLogout = async () => {
    setLoggingOut(true);
    try {
      await fetch('/api/admin/auth/logout', { method: 'POST', credentials: 'same-origin' });
      window.location.assign('/admin/login');
    } finally {
      setLoggingOut(false);
    }
  };

  return (
    <div className="min-h-screen bg-[#07110b] text-neutral-100 flex">
      {/* Mobile overlay */}
      {sidebarOpen && (
        <div
          className="fixed inset-0 z-40 bg-black/60 backdrop-blur-sm lg:hidden"
          onClick={() => setSidebarOpen(false)}
        />
      )}

      {/* Sidebar */}
      <aside
        className={`fixed inset-y-0 left-0 z-50 w-64 bg-[#0b1911] border-r border-emerald-500/15 flex flex-col transition-transform duration-200 lg:static lg:translate-x-0 ${
          sidebarOpen ? 'translate-x-0' : '-translate-x-full'
        }`}
      >
        <div className="h-16 px-5 flex items-center justify-between border-b border-emerald-500/15">
          <Link href="/admin" className="flex items-center gap-2.5">
            <div className="w-9 h-9 rounded-xl bg-emerald-500/15 border border-emerald-500/30 flex items-center justify-center text-emerald-400">
              <Palmtree className="w-5 h-5" />
            </div>
            <div>
              <div className="text-sm font-extrabold tracking-wide text-white">KSR ADMIN</div>
              <div className="text-[10px] text-emerald-400/80 font-medium">MongoDB Panel</div>
            </div>
          </Link>
          <button
            onClick={() => setSidebarOpen(false)}
            className="lg:hidden p-1.5 text-neutral-400 hover:text-white"
            aria-label="Close sidebar"
          >
            <X className="w-5 h-5" />
          </button>
        </div>

        <nav className="flex-1 p-3 space-y-1 overflow-y-auto">
          {NAV_ITEMS.map((item) => {
            const Icon = item.icon;
            const active =
              item.href === '/admin'
                ? pathname === '/admin'
                : pathname.startsWith(item.href);

            return (
              <Link
                key={item.href}
                href={item.href}
                onClick={() => setSidebarOpen(false)}
                className={`flex items-center gap-3 px-3.5 py-2.5 rounded-xl text-sm font-medium transition-colors ${
                  active
                    ? 'bg-emerald-500/15 text-emerald-300 border border-emerald-500/25'
                    : 'text-neutral-400 hover:text-white hover:bg-white/5'
                }`}
              >
                <Icon className="w-4 h-4 flex-shrink-0" />
                <span>{item.label}</span>
              </Link>
            );
          })}
        </nav>

        <div className="p-3 border-t border-emerald-500/15 space-y-2">
          <a
            href={process.env.NEXT_PUBLIC_FRONTEND_URL || 'http://localhost:3000'}
            target="_blank"
            rel="noopener noreferrer"
            className="flex items-center justify-between px-3.5 py-2 rounded-xl text-xs font-medium text-neutral-400 hover:text-white hover:bg-white/5 transition-colors"
          >
            <span>View Live Storefront</span>
            <ExternalLink className="w-3.5 h-3.5" />
          </a>

          <div className="px-3.5 py-2 rounded-xl bg-black/25 border border-white/5">
            <div className="text-[11px] text-neutral-400 truncate">{adminEmail}</div>
          </div>

          <button
            onClick={handleLogout}
            disabled={loggingOut}
            className="w-full flex items-center gap-2.5 px-3.5 py-2.5 rounded-xl text-sm font-medium text-red-400 hover:bg-red-500/10 transition-colors cursor-pointer disabled:opacity-50"
          >
            <LogOut className="w-4 h-4" />
            <span>{loggingOut ? 'Signing out...' : 'Sign Out'}</span>
          </button>
        </div>
      </aside>

      {/* Main Content */}
      <div className="flex-1 flex flex-col min-w-0">
        <header className="h-16 px-4 sm:px-6 border-b border-emerald-500/15 bg-[#09150e]/80 backdrop-blur-md flex items-center justify-between sticky top-0 z-30">
          <button
            onClick={() => setSidebarOpen(true)}
            className="lg:hidden p-2 rounded-lg text-neutral-300 hover:bg-white/5"
            aria-label="Open menu"
          >
            <Menu className="w-5 h-5" />
          </button>
          <div className="text-xs text-neutral-400 hidden sm:block">
            KSR Coconuts™ Management Console
          </div>
          <div className="flex items-center gap-3">
            <a
              href={process.env.NEXT_PUBLIC_FRONTEND_URL || 'http://localhost:3000'}
              target="_blank"
              rel="noopener noreferrer"
              className="text-xs px-3 py-1.5 rounded-lg bg-emerald-500/15 text-emerald-300 border border-emerald-500/25 hover:bg-emerald-500/25 transition-colors"
            >
              Open Site
            </a>
          </div>
        </header>

        <main className="flex-1 p-4 sm:p-6 lg:p-8 max-w-7xl w-full mx-auto">
          {children}
        </main>
      </div>
    </div>
  );
}
