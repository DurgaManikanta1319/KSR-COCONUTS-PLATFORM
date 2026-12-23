'use client';

import React, { useEffect, useState, useCallback, useMemo } from 'react';
import { Users, Plus, Search, PhoneCall, X } from 'lucide-react';
import { apiFetch } from '@/lib/api-client';

interface CustomerDoc {
  _id: string;
  name: string;
  phone: string;
  email: string;
  address: string;
  pinCode: string;
  segment: 'retail' | 'wholesale' | 'vip';
  totalOrders: number;
  totalSpent: number;
  notes: string;
}

interface RelatedOrder {
  _id: string;
  orderNumber?: string;
  orderRef?: string;
  customerPhone: string;
  totalAmount: number;
  status: string;
  createdAt: string;
}

interface RelatedInquiry {
  _id: string;
  phone: string;
  type?: string;
  status: string;
  message: string;
  createdAt: string;
}

export default function AdminCustomersPage() {
  const [customers, setCustomers] = useState<CustomerDoc[]>([]);
  const [orders, setOrders] = useState<RelatedOrder[]>([]);
  const [payments, setPayments] = useState<RelatedOrder[]>([]);
  const [inquiries, setInquiries] = useState<RelatedInquiry[]>([]);
  const [search, setSearch] = useState('');
  const [selected, setSelected] = useState<CustomerDoc | null>(null);
  const [showForm, setShowForm] = useState(false);
  const [form, setForm] = useState({ name: '', phone: '', email: '', address: '', pinCode: '', segment: 'retail', notes: '' });
  const [error, setError] = useState('');

  const load = useCallback(async (signal?: AbortSignal) => {
    try {
      const data = await apiFetch<{
        items: CustomerDoc[];
        orders: RelatedOrder[];
        payments: RelatedOrder[];
        inquiries: RelatedInquiry[];
      }>('/api/admin/customers', { signal });
      setCustomers(data.items || []);
      setOrders(data.orders || []);
      setPayments(data.payments || []);
      setInquiries(data.inquiries || []);
      setError('');
    } catch (err) {
      if (err instanceof DOMException && err.name === 'AbortError') return;
      setError(err instanceof Error ? err.message : 'Failed to load customers');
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

  const handleSave = async (e: React.FormEvent) => {
    e.preventDefault();
    setError('');
    try {
      const data = await apiFetch<{ item: CustomerDoc }>('/api/admin/customers', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(form),
      });
      setCustomers((prev) => {
        const exists = prev.some((c) => c._id === data.item._id);
        return exists ? prev.map((c) => (c._id === data.item._id ? data.item : c)) : [data.item, ...prev];
      });
      setShowForm(false);
      setForm({ name: '', phone: '', email: '', address: '', pinCode: '', segment: 'retail', notes: '' });
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to save customer');
    }
  };

  const filtered = useMemo(() => {
    const q = search.trim().toLowerCase();
    if (!q) return customers;
    return customers.filter(
      (c) => c.name.toLowerCase().includes(q) || c.phone.includes(q) || c.pinCode.includes(q)
    );
  }, [customers, search]);

  const selectedOrders = useMemo(
    () =>
      selected
        ? [...orders, ...payments].filter((o) => o.customerPhone === selected.phone)
        : [],
    [selected, orders, payments]
  );

  const selectedInquiries = useMemo(
    () => (selected ? inquiries.filter((i) => i.phone === selected.phone) : []),
    [selected, inquiries]
  );

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl font-bold text-white flex items-center gap-2">
            <Users className="w-6 h-6 text-emerald-400" />
            Customer Management
          </h1>
          <p className="text-sm text-neutral-400 mt-1">
            Customer profiles, contact details, order history, and support history.
          </p>
        </div>
        <button
          onClick={() => setShowForm(true)}
          className="inline-flex items-center gap-2 px-4 py-2.5 rounded-xl bg-emerald-600 hover:bg-emerald-500 text-white text-sm font-semibold cursor-pointer"
        >
          <Plus className="w-4 h-4" />
          <span>Add Customer</span>
        </button>
      </div>

      {error && <div className="p-3.5 rounded-xl bg-red-500/10 border border-red-500/30 text-red-300 text-sm">{error}</div>}

      <div className="relative max-w-md">
        <Search className="w-4 h-4 text-neutral-500 absolute left-3.5 top-1/2 -translate-y-1/2" />
        <input
          value={search}
          onChange={(e) => setSearch(e.target.value)}
          placeholder="Search by name, phone, or PIN code..."
          className="w-full pl-10 pr-4 py-2 rounded-xl bg-[#0b1911] border border-white/10 text-sm text-white"
        />
      </div>

      {showForm && (
        <form onSubmit={handleSave} className="p-5 rounded-2xl bg-[#0b1911] border border-emerald-500/25 space-y-3">
          <div className="flex items-center justify-between">
            <h2 className="text-sm font-bold text-white">Add / Update Customer</h2>
            <button type="button" onClick={() => setShowForm(false)} className="text-neutral-400 hover:text-white"><X className="w-4 h-4" /></button>
          </div>
          <div className="grid grid-cols-1 md:grid-cols-3 gap-3">
            <input required value={form.name} onChange={(e) => setForm({ ...form, name: e.target.value })} placeholder="Customer Name" className="px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white" />
            <input required value={form.phone} onChange={(e) => setForm({ ...form, phone: e.target.value })} placeholder="Phone Number" className="px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white" />
            <select value={form.segment} onChange={(e) => setForm({ ...form, segment: e.target.value })} className="px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white">
              <option value="retail">Retail</option>
              <option value="wholesale">Wholesale</option>
              <option value="vip">VIP</option>
            </select>
          </div>
          <div className="grid grid-cols-1 md:grid-cols-3 gap-3">
            <input value={form.email} onChange={(e) => setForm({ ...form, email: e.target.value })} placeholder="Email" className="px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white" />
            <input value={form.address} onChange={(e) => setForm({ ...form, address: e.target.value })} placeholder="Address" className="px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white" />
            <input value={form.pinCode} onChange={(e) => setForm({ ...form, pinCode: e.target.value })} placeholder="PIN Code" className="px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white" />
          </div>
          <button type="submit" className="px-4 py-2 rounded-xl bg-emerald-600 hover:bg-emerald-500 text-white text-sm font-semibold cursor-pointer">Save Customer</button>
        </form>
      )}

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        <div className="lg:col-span-2 space-y-3">
          {filtered.length === 0 ? (
            <div className="p-8 rounded-2xl bg-[#0b1911] border border-white/10 text-center text-sm text-neutral-400">
              No customers found.
            </div>
          ) : (
            filtered.map((c) => (
              <div
                key={c._id}
                onClick={() => setSelected(c)}
                className={`p-4 rounded-2xl bg-[#0b1911] border cursor-pointer transition-colors flex items-center justify-between ${
                  selected?._id === c._id ? 'border-emerald-500/50' : 'border-emerald-500/15 hover:border-emerald-500/35'
                }`}
              >
                <div>
                  <div className="flex items-center gap-2">
                    <span className="font-semibold text-white">{c.name}</span>
                    <span className="text-[10px] uppercase px-2 py-0.5 rounded-full bg-emerald-500/15 text-emerald-300">
                      {c.segment}
                    </span>
                  </div>
                  <div className="text-xs text-neutral-400 mt-1">
                    {c.phone} {c.pinCode ? `• PIN ${c.pinCode}` : ''} • {c.totalOrders} orders • ₹{c.totalSpent}
                  </div>
                </div>
                <a href={`tel:${c.phone}`} onClick={(e) => e.stopPropagation()} className="p-2 rounded-xl bg-emerald-500/15 text-emerald-300 hover:bg-emerald-500/25">
                  <PhoneCall className="w-4 h-4" />
                </a>
              </div>
            ))
          )}
        </div>

        <div className="p-5 rounded-2xl bg-[#0b1911] border border-emerald-500/15 space-y-4">
          <h2 className="text-sm font-bold text-white">Customer 360° View</h2>
          {!selected ? (
            <p className="text-xs text-neutral-400">Select a customer to view order &amp; support history.</p>
          ) : (
            <div className="space-y-4 text-xs">
              <div>
                <div className="text-white font-semibold text-sm">{selected.name}</div>
                <div className="text-neutral-400">{selected.phone} {selected.email ? `• ${selected.email}` : ''}</div>
                {selected.address && <div className="text-neutral-400 mt-1">{selected.address}</div>}
              </div>

              <div>
                <div className="font-semibold text-emerald-300 mb-1.5">Order &amp; Payment History ({selectedOrders.length})</div>
                {selectedOrders.length === 0 ? (
                  <p className="text-neutral-500">No orders yet.</p>
                ) : (
                  <div className="space-y-1.5 max-h-40 overflow-y-auto">
                    {selectedOrders.map((o) => (
                      <div key={o._id} className="p-2 rounded-lg bg-black/25 flex justify-between">
                        <span className="text-white">{o.orderNumber || o.orderRef}</span>
                        <span className="text-emerald-300">₹{o.totalAmount} ({o.status})</span>
                      </div>
                    ))}
                  </div>
                )}
              </div>

              <div>
                <div className="font-semibold text-amber-300 mb-1.5">Support &amp; Enquiries ({selectedInquiries.length})</div>
                {selectedInquiries.length === 0 ? (
                  <p className="text-neutral-500">No enquiries recorded.</p>
                ) : (
                  <div className="space-y-1.5 max-h-40 overflow-y-auto">
                    {selectedInquiries.map((inq) => (
                      <div key={inq._id} className="p-2 rounded-lg bg-black/25">
                        <div className="text-white font-medium">{inq.status} • {inq.type || 'inquiry'}</div>
                        <div className="text-neutral-400 line-clamp-2">{inq.message}</div>
                      </div>
                    ))}
                  </div>
                )}
              </div>
            </div>
          )}
        </div>
      </div>
    </div>
  );
}
