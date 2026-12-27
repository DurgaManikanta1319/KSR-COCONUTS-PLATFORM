'use client';

import React, { useCallback, useEffect, useState } from 'react';
import { Bug, Lightbulb, MessageSquarePlus, RefreshCw, Trash2, ExternalLink } from 'lucide-react';

interface FeedbackDoc {
  _id: string;
  category: 'Bug Report' | 'Feature Request' | 'General Suggestion';
  subject: string;
  message: string;
  screenshotDataUrl?: string;
  customerName: string;
  phone: string;
  appVersion: string;
  status: 'new' | 'reviewing' | 'resolved';
  createdAt: string;
}

export default function AdminFeedbackPage() {
  const [items, setItems] = useState<FeedbackDoc[]>([]);
  const [statusFilter, setStatusFilter] = useState<'all' | FeedbackDoc['status']>('all');
  const [categoryFilter, setCategoryFilter] = useState<'all' | FeedbackDoc['category']>('all');
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [previewImg, setPreviewImg] = useState<string | null>(null);

  const load = useCallback(async () => {
    setLoading(true);
    try {
      const params = new URLSearchParams();
      if (statusFilter !== 'all') params.set('status', statusFilter);
      if (categoryFilter !== 'all') params.set('category', categoryFilter);
      const res = await fetch(`/api/admin/feedback?${params.toString()}`);
      const data = await res.json();
      if (!res.ok) throw new Error(data.error || 'Failed to load feedback');
      setItems(data.items || []);
      setError('');
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to load feedback');
    } finally {
      setLoading(false);
    }
  }, [statusFilter, categoryFilter]);

  useEffect(() => {
    void load();
  }, [load]);

  const updateStatus = async (id: string, status: FeedbackDoc['status']) => {
    try {
      const res = await fetch('/api/admin/feedback', {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ id, status }),
      });
      const data = await res.json();
      if (!res.ok) throw new Error(data.error || 'Update failed');
      setItems((prev) => prev.map((it) => (it._id === id ? data.item : it)));
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to update status');
    }
  };

  const deleteItem = async (id: string) => {
    if (!confirm('Delete this feedback entry?')) return;
    try {
      const res = await fetch(`/api/admin/feedback?id=${encodeURIComponent(id)}`, {
        method: 'DELETE',
      });
      if (!res.ok) {
        const data = await res.json();
        throw new Error(data.error || 'Delete failed');
      }
      setItems((prev) => prev.filter((it) => it._id !== id));
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Delete failed');
    }
  };

  const categoryIcon = (cat: FeedbackDoc['category']) => {
    if (cat === 'Bug Report') return <Bug className="w-4 h-4 text-red-400" />;
    if (cat === 'Feature Request') return <Lightbulb className="w-4 h-4 text-amber-400" />;
    return <MessageSquarePlus className="w-4 h-4 text-emerald-400" />;
  };

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl font-bold text-white">App Feedback Inbox</h1>
          <p className="text-sm text-emerald-200/70">
            Bug reports, feature requests, and suggestions submitted from the Buddy Help Center.
          </p>
        </div>
        <button
          onClick={() => void load()}
          className="inline-flex items-center gap-2 rounded-xl bg-emerald-500/20 border border-emerald-500/40 px-4 py-2 text-sm font-semibold text-emerald-200 hover:bg-emerald-500/30"
        >
          <RefreshCw className={`w-4 h-4 ${loading ? 'animate-spin' : ''}`} />
          Refresh
        </button>
      </div>

      <div className="flex flex-wrap gap-3">
        <select
          value={statusFilter}
          onChange={(e) => setStatusFilter(e.target.value as typeof statusFilter)}
          className="rounded-xl bg-[#0B291B] border border-emerald-500/30 px-3 py-2 text-sm text-white"
        >
          <option value="all">All Statuses</option>
          <option value="new">New</option>
          <option value="reviewing">Reviewing</option>
          <option value="resolved">Resolved</option>
        </select>
        <select
          value={categoryFilter}
          onChange={(e) => setCategoryFilter(e.target.value as typeof categoryFilter)}
          className="rounded-xl bg-[#0B291B] border border-emerald-500/30 px-3 py-2 text-sm text-white"
        >
          <option value="all">All Categories</option>
          <option value="Bug Report">Bug Report</option>
          <option value="Feature Request">Feature Request</option>
          <option value="General Suggestion">General Suggestion</option>
        </select>
      </div>

      {error && (
        <div className="rounded-xl border border-red-500/40 bg-red-500/10 p-4 text-sm text-red-200">
          {error}
        </div>
      )}

      {loading ? (
        <div className="rounded-2xl border border-emerald-500/20 bg-[#0A2418] p-8 text-center text-emerald-200/70">
          Loading feedback...
        </div>
      ) : items.length === 0 ? (
        <div className="rounded-2xl border border-emerald-500/20 bg-[#0A2418] p-8 text-center text-emerald-200/70">
          No feedback submissions found for the selected filters.
        </div>
      ) : (
        <div className="grid gap-4">
          {items.map((item) => {
            const digits = (item.phone || '').replace(/\D/g, '');
            const waUrl = digits
              ? `https://wa.me/${digits.length === 10 ? `91${digits}` : digits}?text=${encodeURIComponent(
                  `Hi ${item.customerName}, thanks for your KSR Coconuts feedback regarding "${item.subject}".`
                )}`
              : null;

            return (
              <div
                key={item._id}
                className="rounded-2xl border border-emerald-500/25 bg-[#0A2418] p-5 space-y-3"
              >
                <div className="flex flex-wrap items-start justify-between gap-3">
                  <div className="space-y-1">
                    <div className="flex flex-wrap items-center gap-2">
                      {categoryIcon(item.category)}
                      <span className="text-xs font-semibold uppercase tracking-wider text-emerald-300">
                        {item.category}
                      </span>
                      <span className="text-xs text-emerald-200/50">
                        • v{item.appVersion} • {new Date(item.createdAt).toLocaleString()}
                      </span>
                    </div>
                    <h2 className="text-lg font-bold text-white">{item.subject}</h2>
                    <p className="text-xs text-emerald-200/70">
                      From: <span className="font-semibold text-white">{item.customerName}</span>
                      {item.phone ? ` (${item.phone})` : ''}
                    </p>
                  </div>

                  <div className="flex items-center gap-2">
                    <select
                      value={item.status}
                      onChange={(e) =>
                        void updateStatus(item._id, e.target.value as FeedbackDoc['status'])
                      }
                      className="rounded-lg bg-[#071D13] border border-emerald-500/35 px-2.5 py-1.5 text-xs font-semibold text-white"
                    >
                      <option value="new">New</option>
                      <option value="reviewing">Reviewing</option>
                      <option value="resolved">Resolved</option>
                    </select>
                    {waUrl && (
                      <a
                        href={waUrl}
                        target="_blank"
                        rel="noreferrer"
                        className="inline-flex items-center gap-1 rounded-lg bg-emerald-500 px-2.5 py-1.5 text-xs font-bold text-[#073B25] hover:bg-emerald-400"
                      >
                        Reply <ExternalLink className="w-3.5 h-3.5" />
                      </a>
                    )}
                    <button
                      onClick={() => void deleteItem(item._id)}
                      className="rounded-lg border border-red-500/30 p-1.5 text-red-300 hover:bg-red-500/20"
                      title="Delete feedback"
                    >
                      <Trash2 className="w-4 h-4" />
                    </button>
                  </div>
                </div>

                <p className="whitespace-pre-wrap rounded-xl bg-[#071D13] p-3.5 text-sm text-emerald-50/90">
                  {item.message}
                </p>

                {item.screenshotDataUrl && (
                  <div>
                    <p className="mb-1.5 text-xs font-semibold text-emerald-300">
                      Attached Screenshot (click to enlarge):
                    </p>
                    <button
                      type="button"
                      onClick={() => setPreviewImg(item.screenshotDataUrl || null)}
                      className="overflow-hidden rounded-xl border border-emerald-500/30"
                    >
                      <img
                        src={item.screenshotDataUrl}
                        alt="Feedback screenshot"
                        className="max-h-40 w-auto object-contain"
                      />
                    </button>
                  </div>
                )}
              </div>
            );
          })}
        </div>
      )}

      {previewImg && (
        <div
          onClick={() => setPreviewImg(null)}
          className="fixed inset-0 z-50 flex items-center justify-center bg-black/80 p-6"
        >
          <img
            src={previewImg}
            alt="Full screenshot"
            className="max-h-[85vh] max-w-full rounded-2xl border border-emerald-400/40"
          />
        </div>
      )}
    </div>
  );
}
