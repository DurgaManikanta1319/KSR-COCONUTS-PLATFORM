'use client';

import React, { useCallback, useEffect, useMemo, useState } from 'react';
import {
  Bell,
  Send,
  Smartphone,
  Globe,
  Layers,
  Tag,
  TrendingDown,
  Truck,
  Megaphone,
  Trash2,
  RefreshCw,
  Eye,
} from 'lucide-react';
import { apiFetch } from '@/lib/api-client';
import AndroidNotificationPreviewModal from '@/components/admin/AndroidNotificationPreviewModal';
import AdminMessagesPage from '../messages/page';

interface NotificationDoc {
  _id: string;
  title: string;
  message: string;
  target: 'all' | 'website' | 'app';
  type: 'promo' | 'price_drop' | 'order' | 'general' | 'festival';
  sentBy?: string;
  createdAt: string;
}

interface LibraryTemplate {
  _id: string;
  category: string;
  trigger: string;
  title: string;
  message: string;
  notificationType: NotificationDoc['type'];
  target: NotificationDoc['target'];
}

interface LibraryCategory {
  id: string;
  label: string;
}

const QUICK_TEMPLATES: Array<{
  label: string;
  title: string;
  message: string;
  type: NotificationDoc['type'];
  target: NotificationDoc['target'];
}> = [
  {
    label: '5:30 AM Harvest Ready',
    title: '🌴 5:30 AM Fresh Harvest Ready!',
    message: 'Today’s tender coconuts & cold-pressed oil from Ethakota are in stock. Order now!',
    type: 'general',
    target: 'all',
  },
  {
    label: 'Price Drop Alert',
    title: '💸 Coconut Price Drop Today',
    message: 'Special farm-direct pricing on Fresh Tender Coconuts & Mature Pooja Coconuts!',
    type: 'price_drop',
    target: 'app',
  },
  {
    label: 'Festival Promo',
    title: '🎉 Use Code GODAVARI10',
    message: 'Enjoy 10% off on your Harvest Bag and Morning Subscriptions today.',
    type: 'promo',
    target: 'all',
  },
  {
    label: 'Dispatch Update',
    title: '🚛 Morning Delivery Dispatched',
    message: 'Ethakota, Ravulapalem & Rajahmundry morning delivery vans are on the way!',
    type: 'order',
    target: 'app',
  },
];

export default function AdminNotificationsPage() {
  const [activeTab, setActiveTab] = useState<'push' | 'library'>('push');
  const [items, setItems] = useState<NotificationDoc[]>([]);
  const [libraryItems, setLibraryItems] = useState<LibraryTemplate[]>([]);
  const [libraryCategories, setLibraryCategories] = useState<LibraryCategory[]>([]);
  const [selectedTemplateId, setSelectedTemplateId] = useState('');
  const [loading, setLoading] = useState(true);
  const [sending, setSending] = useState(false);

  const [title, setTitle] = useState('');
  const [message, setMessage] = useState('');
  const [target, setTarget] = useState<NotificationDoc['target']>('all');
  const [type, setType] = useState<NotificationDoc['type']>('promo');

  const [filterTarget, setFilterTarget] = useState<'all_filter' | NotificationDoc['target']>('all_filter');
  const [previewOpen, setPreviewOpen] = useState(false);
  const [feedback, setFeedback] = useState('');
  const [error, setError] = useState('');

  const load = useCallback(async (signal?: AbortSignal) => {
    setLoading(true);
    try {
      const [data, msgData] = await Promise.all([
        apiFetch<{ items: NotificationDoc[] }>('/api/admin/notifications', { signal }),
        apiFetch<{ items: LibraryTemplate[]; categories: LibraryCategory[] }>('/api/admin/messages', { signal }).catch(() => ({ items: [], categories: [] })),
      ]);
      setItems(data.items || []);
      setLibraryItems(msgData.items || []);
      setLibraryCategories(msgData.categories || []);
      setError('');
    } catch (err) {
      if (err instanceof DOMException && err.name === 'AbortError') return;
      setError(err instanceof Error ? err.message : 'Failed to load notifications');
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    const controller = new AbortController();
    void Promise.resolve().then(() => load(controller.signal));
    const onSync = () => void load();
    window.addEventListener('ksr:sync', onSync);
    return () => {
      controller.abort();
      window.removeEventListener('ksr:sync', onSync);
    };
  }, [load]);

  const handleSend = (e: React.FormEvent) => {
    e.preventDefault();
    setError('');
    setFeedback('');
    if (!title.trim() || !message.trim()) {
      setError('Title and message are required.');
      return;
    }
    setPreviewOpen(true);
  };

  const confirmAndSend = async () => {
    setError('');
    setFeedback('');
    if (!title.trim() || !message.trim()) {
      setError('Title and message are required.');
      return;
    }

    setSending(true);
    try {
      const data = await apiFetch<{ item: NotificationDoc }>('/api/admin/notifications', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          title: title.trim(),
          message: message.trim(),
          target,
          type,
        }),
      });
      setItems((prev) => [data.item, ...prev]);
      setTitle('');
      setMessage('');
      setPreviewOpen(false);
      setFeedback(
        target === 'website'
          ? 'Alert published to Website!'
          : 'Instant push notification sent to Android App!'
      );
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to send notification');
    } finally {
      setSending(false);
    }
  };

  const handleDelete = async (id: string) => {
    if (!confirm('Remove this notification from history & app feed?')) return;
    try {
      await apiFetch(`/api/admin/notifications/${id}`, { method: 'DELETE' });
      setItems((prev) => prev.filter((n) => n._id !== id));
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to delete notification');
    }
  };

  const filteredItems = useMemo(() => {
    if (filterTarget === 'all_filter') return items;
    return items.filter((i) => i.target === filterTarget);
  }, [items, filterTarget]);

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl font-bold text-white flex items-center gap-2">
            <Bell className="w-6 h-6 text-emerald-400" />
            Notifications &amp; Alerts
          </h1>
          <p className="text-sm text-neutral-400 mt-1">
            Broadcast instant Android push alerts, price drops, and harvest updates to your app &amp; website.
          </p>
        </div>
        <button
          onClick={() => void load()}
          className="inline-flex items-center gap-2 px-3.5 py-2 rounded-xl bg-white/5 hover:bg-white/10 border border-emerald-500/20 text-xs font-semibold text-neutral-200 transition-colors self-start"
        >
          <RefreshCw className={`w-3.5 h-3.5 ${loading ? 'animate-spin' : ''}`} />
          Refresh Feed
        </button>
      </div>

      <div className="flex gap-2 border-b border-white/10 pb-2">
        <button
          onClick={() => setActiveTab('push')}
          className={`px-4 py-2 rounded-xl text-sm font-semibold cursor-pointer transition-colors ${
            activeTab === 'push'
              ? 'bg-emerald-500/20 text-emerald-300 border border-emerald-500/30'
              : 'text-neutral-400 hover:text-white hover:bg-white/5'
          }`}
        >
          Send Android Push &amp; History
        </button>
        <button
          onClick={() => setActiveTab('library')}
          className={`px-4 py-2 rounded-xl text-sm font-semibold cursor-pointer transition-colors ${
            activeTab === 'library'
              ? 'bg-emerald-500/20 text-emerald-300 border border-emerald-500/30'
              : 'text-neutral-400 hover:text-white hover:bg-white/5'
          }`}
        >
          Message Library &amp; Auto-Alerts
        </button>
      </div>

      {activeTab === 'library' ? (
        <AdminMessagesPage />
      ) : (
        <>
      {error && (
        <div className="p-3.5 rounded-xl bg-red-500/10 border border-red-500/30 text-sm text-red-300">
          {error}
        </div>
      )}
      {feedback && (
        <div className="p-3.5 rounded-xl bg-emerald-500/10 border border-emerald-500/30 text-sm text-emerald-300">
          {feedback}
        </div>
      )}

      <div className="grid grid-cols-1 lg:grid-cols-12 gap-6">
        {/* Compose Notification */}
        <form
          onSubmit={handleSend}
          className="lg:col-span-5 bg-[#0b1911] border border-emerald-500/15 rounded-2xl p-5 space-y-4 h-fit"
        >
          <div className="flex items-center justify-between">
            <h2 className="text-base font-bold text-white flex items-center gap-2">
              <Send className="w-4 h-4 text-emerald-400" />
              Send Instant Alert
            </h2>
            <span className="text-[11px] px-2.5 py-0.5 rounded-full bg-emerald-500/15 text-emerald-300 font-semibold">
              Live Sync (~10s)
            </span>
          </div>

          {/* Quick Templates */}
          <div>
            <p className="text-[11px] uppercase tracking-wider text-neutral-400 font-semibold mb-2">
              Quick Templates
            </p>
            <div className="flex flex-wrap gap-1.5">
              {QUICK_TEMPLATES.map((tpl) => (
                <button
                  key={tpl.label}
                  type="button"
                  onClick={() => {
                    setTitle(tpl.title);
                    setMessage(tpl.message);
                    setType(tpl.type);
                    setTarget(tpl.target);
                  }}
                  className="text-[11px] px-2.5 py-1 rounded-lg bg-white/5 hover:bg-emerald-500/15 border border-white/10 hover:border-emerald-500/35 text-neutral-200 transition-colors"
                >
                  {tpl.label}
                </button>
              ))}
            </div>
          </div>

          {/* Message Library Dropdown */}
          {libraryItems.length > 0 && (
            <div>
              <label className="block text-xs font-medium text-neutral-300 mb-1.5">
                Choose from Message Library ({libraryItems.length} templates)
              </label>
              <select
                value={selectedTemplateId}
                onChange={(e) => {
                  const id = e.target.value;
                  setSelectedTemplateId(id);
                  const found = libraryItems.find((m) => m._id === id);
                  if (found) {
                    setTitle(found.title);
                    setMessage(found.message);
                    setType(found.notificationType || 'general');
                    setTarget(found.target || 'all');
                  }
                }}
                className="w-full px-3 py-2.5 rounded-xl bg-[#07110b] border border-emerald-500/20 text-sm text-white focus:outline-none focus:border-emerald-400"
              >
                <option value="">-- Select a predefined or custom message --</option>
                {libraryCategories.map((cat) => {
                  const groupItems = libraryItems.filter((m) => m.category === cat.id);
                  if (groupItems.length === 0) return null;
                  return (
                    <optgroup key={cat.id} label={cat.label}>
                      {groupItems.map((m) => (
                        <option key={m._id} value={m._id}>
                          {m.trigger} — {m.title}
                        </option>
                      ))}
                    </optgroup>
                  );
                })}
              </select>
            </div>
          )}

          <div>
            <label className="block text-xs font-medium text-neutral-300 mb-1.5">
              Alert Title
            </label>
            <input
              type="text"
              value={title}
              onChange={(e) => setTitle(e.target.value)}
              placeholder="e.g., Fresh 5:30 AM Tender Coconuts Ready!"
              className="w-full px-3.5 py-2.5 rounded-xl bg-[#07110b] border border-emerald-500/20 text-sm text-white placeholder-neutral-500 focus:outline-none focus:border-emerald-400"
              required
            />
          </div>

          <div>
            <label className="block text-xs font-medium text-neutral-300 mb-1.5">
              Alert Message
            </label>
            <textarea
              rows={3}
              value={message}
              onChange={(e) => setMessage(e.target.value)}
              placeholder="Write the message shown in the Android notification tray and in-app alerts..."
              className="w-full px-3.5 py-2.5 rounded-xl bg-[#07110b] border border-emerald-500/20 text-sm text-white placeholder-neutral-500 focus:outline-none focus:border-emerald-400"
              required
            />
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
            <div>
              <label className="block text-xs font-medium text-neutral-300 mb-1.5">
                Target Platform
              </label>
              <select
                value={target}
                onChange={(e) => setTarget(e.target.value as NotificationDoc['target'])}
                className="w-full px-3 py-2.5 rounded-xl bg-[#07110b] border border-emerald-500/20 text-sm text-white focus:outline-none focus:border-emerald-400"
              >
                <option value="all">All (Website + Android App)</option>
                <option value="app">Android App Only</option>
                <option value="website">Website Only</option>
              </select>
            </div>

            <div>
              <label className="block text-xs font-medium text-neutral-300 mb-1.5">
                Alert Type
              </label>
              <select
                value={type}
                onChange={(e) => setType(e.target.value as NotificationDoc['type'])}
                className="w-full px-3 py-2.5 rounded-xl bg-[#07110b] border border-emerald-500/20 text-sm text-white focus:outline-none focus:border-emerald-400"
              >
                <option value="promo">Promo / Offer</option>
                <option value="festival">Festival Greeting</option>
                <option value="price_drop">Price Drop</option>
                <option value="order">Order / Dispatch</option>
                <option value="general">General / Harvest</option>
              </select>
            </div>
          </div>

          <div className="flex items-center gap-2.5">
            <button
              type="button"
              onClick={() => setPreviewOpen(true)}
              className="py-2.5 px-4 rounded-xl bg-white/10 hover:bg-white/15 text-white font-semibold text-sm flex items-center justify-center gap-2 transition-colors"
            >
              <Eye className="w-4 h-4" />
              Preview
            </button>
            <button
              type="submit"
              disabled={sending}
              className="flex-1 py-2.5 px-4 rounded-xl bg-emerald-500 hover:bg-emerald-400 disabled:opacity-50 text-[#07110b] font-bold text-sm flex items-center justify-center gap-2 transition-colors"
            >
              <Send className="w-4 h-4" />
              {sending ? 'Sending...' : 'Preview & Push Notification'}
            </button>
          </div>
        </form>

        <AndroidNotificationPreviewModal
          open={previewOpen}
          title={title}
          message={message}
          confirmLabel="Confirm & Push Now"
          sending={sending}
          onClose={() => setPreviewOpen(false)}
          onConfirm={confirmAndSend}
        />

        {/* Sent History & Feed */}
        <div className="lg:col-span-7 bg-[#0b1911] border border-emerald-500/15 rounded-2xl p-5 space-y-4">
          <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3">
            <h2 className="text-base font-bold text-white">
              Sent Alerts History ({filteredItems.length})
            </h2>
            <div className="flex items-center gap-1.5 bg-[#07110b] p-1 rounded-xl border border-emerald-500/15">
              {(
                [
                  { id: 'all_filter', label: 'All' },
                  { id: 'all', label: 'Both' },
                  { id: 'app', label: 'App' },
                  { id: 'website', label: 'Web' },
                ] as const
              ).map((tab) => (
                <button
                  key={tab.id}
                  type="button"
                  onClick={() => setFilterTarget(tab.id)}
                  className={`px-2.5 py-1 rounded-lg text-xs font-semibold transition-colors ${
                    filterTarget === tab.id
                      ? 'bg-emerald-500/20 text-emerald-300'
                      : 'text-neutral-400 hover:text-white'
                  }`}
                >
                  {tab.label}
                </button>
              ))}
            </div>
          </div>

          {loading && items.length === 0 ? (
            <div className="py-12 text-center text-sm text-neutral-400">
              Loading notifications...
            </div>
          ) : filteredItems.length === 0 ? (
            <div className="py-12 text-center text-sm text-neutral-400">
              No notifications sent yet. Use the form to push an instant alert to your Android app!
            </div>
          ) : (
            <div className="space-y-3 max-h-[560px] overflow-y-auto pr-1">
              {filteredItems.map((n) => {
                const TypeIcon =
                  n.type === 'price_drop'
                    ? TrendingDown
                    : n.type === 'order'
                      ? Truck
                      : n.type === 'general'
                        ? Megaphone
                        : Tag;
                const TargetIcon =
                  n.target === 'app'
                    ? Smartphone
                    : n.target === 'website'
                      ? Globe
                      : Layers;

                return (
                  <div
                    key={n._id}
                    className="p-4 rounded-xl bg-[#07110b] border border-emerald-500/15 flex items-start justify-between gap-3"
                  >
                    <div className="flex items-start gap-3 min-w-0">
                      <div className="w-9 h-9 rounded-xl bg-emerald-500/15 text-emerald-400 flex items-center justify-center shrink-0 mt-0.5">
                        <TypeIcon className="w-4 h-4" />
                      </div>
                      <div className="min-w-0">
                        <div className="flex flex-wrap items-center gap-2">
                          <h3 className="text-sm font-bold text-white truncate">
                            {n.title}
                          </h3>
                          <span className="inline-flex items-center gap-1 text-[10px] px-2 py-0.5 rounded-full bg-white/5 border border-white/10 text-neutral-300 font-semibold uppercase">
                            <TargetIcon className="w-3 h-3 text-emerald-400" />
                            {n.target}
                          </span>
                          <span className="text-[10px] px-2 py-0.5 rounded-full bg-emerald-500/10 text-emerald-300 font-semibold uppercase">
                            {n.type.replace('_', ' ')}
                          </span>
                        </div>
                        <p className="text-xs text-neutral-300 mt-1 leading-relaxed">
                          {n.message}
                        </p>
                        <p className="text-[11px] text-neutral-500 mt-1.5">
                          {new Date(n.createdAt).toLocaleString()}
                          {n.sentBy ? ` • by ${n.sentBy}` : ''}
                        </p>
                      </div>
                    </div>
                    <button
                      type="button"
                      onClick={() => void handleDelete(n._id)}
                      title="Delete notification"
                      className="p-1.5 rounded-lg text-neutral-500 hover:text-red-400 hover:bg-red-500/10 transition-colors shrink-0"
                    >
                      <Trash2 className="w-4 h-4" />
                    </button>
                  </div>
                );
              })}
            </div>
          )}
        </div>
      </div>
        </>
      )}
    </div>
  );
}
