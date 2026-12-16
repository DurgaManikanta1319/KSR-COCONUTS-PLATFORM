'use client';

import React, { useEffect, useState, useCallback } from 'react';
import { Trash2, PhoneCall } from 'lucide-react';

interface InquiryDoc {
  _id: string;
  section: string;
  type?: 'retail' | 'wholesale' | 'complaint' | 'support';
  priority?: 'low' | 'medium' | 'high';
  productName: string;
  customerName: string;
  phone: string;
  email: string;
  quantity: string;
  message: string;
  status: 'new' | 'contacted' | 'in_progress' | 'resolved' | 'closed';
  notes: string;
  createdAt: string;
}

export default function AdminInquiriesPage() {
  const [items, setItems] = useState<InquiryDoc[]>([]);
  const [filter, setFilter] = useState<'all' | InquiryDoc['status']>('all');
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  const load = useCallback(async (signal?: AbortSignal) => {
    try {
      const res = await fetch('/api/admin/inquiries', { signal });
      const data = await res.json();
      if (!res.ok) throw new Error(data.error || 'Failed to load inquiries');
      setItems(data.items || []);
      setError('');
    } catch (err) {
      if (err instanceof DOMException && err.name === 'AbortError') return;
      setError(err instanceof Error ? err.message : 'Failed to load');
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    const controller = new AbortController();
    void Promise.resolve().then(() => load(controller.signal));

    const onSync = (ev: Event) => {
      const detail = (ev as CustomEvent<{ resource?: string }>).detail;
      if (!detail?.resource || detail.resource === 'inquiries') {
        void load();
      }
    };
    window.addEventListener('ksr:sync', onSync);
    return () => {
      controller.abort();
      window.removeEventListener('ksr:sync', onSync);
    };
  }, [load]);

  const updateInquiry = async (id: string, patch: Partial<InquiryDoc>) => {
    setError('');
    try {
      const res = await fetch(`/api/admin/inquiries/${id}`, {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(patch),
      });
      const data = await res.json();
      if (!res.ok) throw new Error(data.error || 'Failed to update inquiry');
      setItems((prev) => prev.map((inq) => (inq._id === id ? data.item || { ...inq, ...patch } : inq)));
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to update inquiry');
    }
  };

  const handleDelete = async (id: string) => {
    if (!confirm('Delete this inquiry?')) return;
    setError('');
    try {
      const res = await fetch(`/api/admin/inquiries/${id}`, { method: 'DELETE' });
      if (!res.ok) throw new Error('Failed to delete inquiry');
      setItems((prev) => prev.filter((inq) => inq._id !== id));
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Delete failed');
    }
  };

  const filtered =
    filter === 'all' ? items : items.filter((item) => item.status === filter);

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
        <div>
          <h1 className="text-2xl font-bold text-white">Inquiries &amp; Leads</h1>
          <p className="text-sm text-neutral-400 mt-1">
            Track wholesale and retail inquiries submitted from the storefront.
          </p>
        </div>

        <div className="flex flex-wrap gap-2">
          {(['all', 'new', 'contacted', 'in_progress', 'resolved', 'closed'] as const).map((status) => (
            <button
              key={status}
              onClick={() => setFilter(status)}
              className={`px-3 py-1.5 rounded-xl text-xs font-semibold capitalize cursor-pointer ${
                filter === status
                  ? 'bg-emerald-500/20 text-emerald-300 border border-emerald-500/30'
                  : 'bg-white/5 text-neutral-400 hover:text-white'
              }`}
            >
              {status.replace('_', ' ')}
            </button>
          ))}
        </div>
      </div>

      {error && (
        <div className="p-3.5 rounded-xl bg-red-500/10 border border-red-500/30 text-red-300 text-sm">
          {error}
        </div>
      )}

      {loading ? (
        <div className="text-sm text-neutral-400">Loading inquiries...</div>
      ) : filtered.length === 0 ? (
        <div className="p-8 rounded-2xl bg-[#0b1911] border border-white/10 text-center text-sm text-neutral-400">
          No inquiries found for this filter.
        </div>
      ) : (
        <div className="space-y-3">
          {filtered.map((inq) => (
            <div
              key={inq._id}
              className="p-5 rounded-2xl bg-[#0b1911] border border-emerald-500/15 flex flex-col md:flex-row md:items-center md:justify-between gap-4"
            >
              <div className="space-y-1">
                <div className="flex items-center gap-2.5">
                  <span className="font-semibold text-white">{inq.customerName}</span>
                  <span className="text-[11px] uppercase px-2 py-0.5 rounded-full bg-white/5 text-neutral-300">
                    {inq.section}
                  </span>
                  {inq.productName && (
                    <span className="text-[11px] px-2 py-0.5 rounded-full bg-emerald-500/15 text-emerald-300">
                      {inq.productName}
                    </span>
                  )}
                </div>
                <div className="text-xs text-neutral-400 flex flex-wrap gap-3">
                  <span>Phone: {inq.phone}</span>
                  {inq.email && <span>Email: {inq.email}</span>}
                  {inq.quantity && <span>Qty: {inq.quantity}</span>}
                  <span>{new Date(inq.createdAt).toLocaleString()}</span>
                </div>
                {inq.message && (
                  <p className="text-sm text-neutral-300 pt-1">{inq.message}</p>
                )}
              </div>

              <div className="flex items-center gap-2">
                <a
                  href={`tel:${inq.phone}`}
                  className="p-2 rounded-xl bg-emerald-500/15 text-emerald-300 hover:bg-emerald-500/25"
                  title="Call customer"
                >
                  <PhoneCall className="w-4 h-4" />
                </a>
                <select
                  value={inq.type || 'retail'}
                  onChange={(e) =>
                    void updateInquiry(inq._id, { type: e.target.value as InquiryDoc['type'] })
                  }
                  className="px-2.5 py-1.5 rounded-xl bg-black/30 border border-white/10 text-xs text-white"
                >
                  <option value="retail">Retail</option>
                  <option value="wholesale">Wholesale</option>
                  <option value="complaint">Complaint</option>
                  <option value="support">Support</option>
                </select>
                <select
                  value={inq.status}
                  onChange={(e) =>
                    void updateInquiry(inq._id, { status: e.target.value as InquiryDoc['status'] })
                  }
                  className="px-3 py-1.5 rounded-xl bg-black/30 border border-white/10 text-xs text-white"
                >
                  <option value="new">New</option>
                  <option value="contacted">Contacted</option>
                  <option value="in_progress">In Progress</option>
                  <option value="resolved">Resolved</option>
                  <option value="closed">Closed</option>
                </select>
                <button
                  onClick={() => handleDelete(inq._id)}
                  className="p-2 rounded-xl text-red-400 hover:bg-red-500/10 cursor-pointer"
                  title="Delete"
                >
                  <Trash2 className="w-4 h-4" />
                </button>
              </div>
            </div>
          ))}
        </div>
      )}
    </div>
  );
}
