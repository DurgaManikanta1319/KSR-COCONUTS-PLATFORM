'use client';

import React, { useEffect, useState, useCallback, useMemo } from 'react';
import {
  Plus,
  Printer,
  Trash2,
  Pencil,
  Check,
  ArrowLeft,
  MessageSquare,
  Receipt,
  Eye,
} from 'lucide-react';
import type { IInvoice, IInvoiceItem, InvoiceBillType, InvoiceStatus } from '@/types/invoice';
import { InvoicePreview } from '@/components/admin/InvoicePreview';

interface InvoiceDoc extends IInvoice {
  _id: string;
  createdAt?: string;
}

interface CatalogProduct {
  _id: string;
  slug: string;
  title: { en: string };
  price: string;
}

interface CatalogZone {
  _id: string;
  key: string;
  name: { en: string };
  baseFee: number;
}

function parsePriceNumber(priceLabel: string): { rate: number; unit: string } {
  const numMatch = priceLabel.match(/(\d+(?:\.\d+)?)/);
  const unitMatch = priceLabel.split('/')[1]?.trim() || 'pcs';
  return {
    rate: numMatch ? Number(numMatch[1]) : 0,
    unit: unitMatch,
  };
}

function makeEmptyInvoice(nextSeq: number): IInvoice {
  const today = new Date().toISOString().slice(0, 10);
  return {
    invoiceNumber: `KSR-${new Date().getFullYear()}-${String(nextSeq).padStart(4, '0')}`,
    billType: 'TAX INVOICE',
    status: 'pending',
    issueDate: today,
    dueDate: '',
    customer: {
      name: '',
      phone: '',
      email: '',
      address: '',
      gstin: '',
    },
    dispatch: {
      deliveryZone: '',
      vehicleNumber: '',
      driverContact: '',
    },
    items: [
      {
        name: 'Fresh Tender Coconut',
        description: '',
        hsnCode: '0801',
        unit: 'piece',
        quantity: 100,
        rate: 35,
        amount: 3500,
      },
    ],
    subtotal: 3500,
    discountPercent: 0,
    discountAmount: 0,
    deliveryCharge: 0,
    taxPercent: 0,
    taxAmount: 0,
    grandTotal: 3500,
    amountPaid: 0,
    balanceDue: 3500,
    paymentMethod: 'UPI / QR',
    upiId: '9989152333@ybl',
    notes: 'Thank you for choosing KSR Coconuts™ — Fresh Farm Produce Direct From Ethakota!',
    terms:
      '1. Fresh agricultural produce; please inspect quality upon delivery.\n2. Goods once dispatched are subject to East Godavari jurisdiction.',
  };
}

export default function AdminInvoicesPage() {
  const [invoices, setInvoices] = useState<InvoiceDoc[]>([]);
  const [products, setProducts] = useState<CatalogProduct[]>([]);
  const [zones, setZones] = useState<CatalogZone[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [search, setSearch] = useState('');
  const [statusFilter, setStatusFilter] = useState<'all' | InvoiceStatus>('all');

  const [mode, setMode] = useState<'list' | 'edit' | 'preview'>('list');
  const [editingId, setEditingId] = useState<string | null>(null);
  const [draft, setDraft] = useState<IInvoice>(() => makeEmptyInvoice(1));
  const [saving, setSaving] = useState(false);

  const loadAll = useCallback(async (signal?: AbortSignal) => {
    try {
      const [invRes, prodRes, zoneRes] = await Promise.all([
        fetch('/api/admin/invoices', { signal }),
        fetch('/api/admin/products', { signal }),
        fetch('/api/admin/delivery', { signal }),
      ]);
      const [invData, prodData, zoneData] = await Promise.all([
        invRes.json(),
        prodRes.json(),
        zoneRes.json(),
      ]);
      if (!invRes.ok) throw new Error(invData.error || 'Failed to load invoices');
      setInvoices(invData.items || []);
      setProducts(prodData.items || []);
      setZones(zoneData.items || []);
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
    void Promise.resolve().then(() => loadAll(controller.signal));
    return () => controller.abort();
  }, [loadAll]);

  const computedInvoice = useMemo<IInvoice>(() => {
    const items = draft.items.map((item) => ({
      ...item,
      amount: Math.round(Number(item.quantity || 0) * Number(item.rate || 0) * 100) / 100,
    }));
    const subtotal = items.reduce((sum, i) => sum + i.amount, 0);
    const discountAmount = Math.round(((subtotal * Number(draft.discountPercent || 0)) / 100) * 100) / 100;
    const taxable = Math.max(0, subtotal - discountAmount + Number(draft.deliveryCharge || 0));
    const taxAmount = Math.round(((taxable * Number(draft.taxPercent || 0)) / 100) * 100) / 100;
    const grandTotal = Math.round((taxable + taxAmount) * 100) / 100;
    const paid = Number(draft.amountPaid || 0);
    const balanceDue = Math.max(0, Math.round((grandTotal - paid) * 100) / 100);
    return {
      ...draft,
      items,
      subtotal,
      discountAmount,
      taxAmount,
      grandTotal,
      balanceDue,
    };
  }, [draft]);

  const openCreate = () => {
    setEditingId(null);
    setDraft(makeEmptyInvoice(invoices.length + 1));
    setMode('edit');
  };

  const openEdit = (inv: InvoiceDoc) => {
    setEditingId(inv._id);
    setDraft({
      invoiceNumber: inv.invoiceNumber,
      billType: inv.billType,
      status: inv.status,
      issueDate: inv.issueDate,
      dueDate: inv.dueDate || '',
      customer: { ...inv.customer },
      dispatch: { ...inv.dispatch },
      items: inv.items.map((i) => ({ ...i })),
      subtotal: inv.subtotal,
      discountPercent: inv.discountPercent,
      discountAmount: inv.discountAmount,
      deliveryCharge: inv.deliveryCharge,
      taxPercent: inv.taxPercent,
      taxAmount: inv.taxAmount,
      grandTotal: inv.grandTotal,
      amountPaid: inv.amountPaid,
      balanceDue: inv.balanceDue,
      paymentMethod: inv.paymentMethod,
      upiId: inv.upiId,
      notes: inv.notes,
      terms: inv.terms,
    });
    setMode('edit');
  };

  const openPreview = (inv: InvoiceDoc) => {
    setEditingId(inv._id);
    setDraft(inv);
    setMode('preview');
  };

  const updateItem = (idx: number, patch: Partial<IInvoiceItem>) => {
    setDraft((prev) => ({
      ...prev,
      items: prev.items.map((item, i) => (i === idx ? { ...item, ...patch } : item)),
    }));
  };

  const addLineItem = () => {
    setDraft((prev) => ({
      ...prev,
      items: [
        ...prev.items,
        {
          name: '',
          description: '',
          hsnCode: '0801',
          unit: 'piece',
          quantity: 1,
          rate: 0,
          amount: 0,
        },
      ],
    }));
  };

  const removeLineItem = (idx: number) => {
    setDraft((prev) => ({
      ...prev,
      items: prev.items.filter((_, i) => i !== idx),
    }));
  };

  const handleProductPick = (idx: number, productId: string) => {
    if (productId === '__custom__') {
      updateItem(idx, { name: '', description: '', rate: 0 });
      return;
    }
    const prod = products.find((p) => p._id === productId);
    if (!prod) return;
    const { rate, unit } = parsePriceNumber(prod.price);
    updateItem(idx, { name: prod.title.en, rate, unit });
  };

  const handleZonePick = (zoneKey: string) => {
    const z = zones.find((item) => item.key === zoneKey);
    if (!z) {
      setDraft((prev) => ({
        ...prev,
        dispatch: { ...prev.dispatch, deliveryZone: zoneKey },
      }));
      return;
    }
    setDraft((prev) => ({
      ...prev,
      dispatch: { ...prev.dispatch, deliveryZone: z.name.en },
      deliveryCharge: z.baseFee,
    }));
  };

  const handleSave = async (e: React.FormEvent) => {
    e.preventDefault();
    setSaving(true);
    setError('');
    try {
      const url = editingId ? `/api/admin/invoices/${editingId}` : '/api/admin/invoices';
      const method = editingId ? 'PATCH' : 'POST';
      const res = await fetch(url, {
        method,
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(computedInvoice),
      });
      const data = await res.json();
      if (!res.ok) throw new Error(data.error || 'Failed to save invoice');
      await loadAll();
      setMode('preview');
      setEditingId(data.item?._id || editingId);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Save failed');
    } finally {
      setSaving(false);
    }
  };

  const handleDelete = async (id: string) => {
    if (!confirm('Delete this invoice?')) return;
    await fetch(`/api/admin/invoices/${id}`, { method: 'DELETE' });
    await loadAll();
  };

  const shareWhatsApp = (inv: IInvoice) => {
    const phone = (inv.customer.phone || '').replace(/\D/g, '');
    const msg = `🌴 *KSR COCONUTS™ — ${inv.billType}*\nInvoice: *#${inv.invoiceNumber}*\nDate: ${inv.issueDate}\nCustomer: ${inv.customer.name}\n\n*Grand Total:* ₹${inv.grandTotal.toLocaleString('en-IN')}\n*Balance Due:* ₹${inv.balanceDue.toLocaleString('en-IN')}\nStatus: ${inv.status.toUpperCase()}\n\nThank you for your business!`;
    const target = phone ? `https://wa.me/${phone.length === 10 ? '91' + phone : phone}` : 'https://wa.me/919989152333';
    window.open(`${target}?text=${encodeURIComponent(msg)}`, '_blank');
  };

  const filteredInvoices = invoices.filter((inv) => {
    const matchesStatus = statusFilter === 'all' || inv.status === statusFilter;
    const q = search.trim().toLowerCase();
    const matchesSearch =
      !q ||
      inv.invoiceNumber.toLowerCase().includes(q) ||
      inv.customer.name.toLowerCase().includes(q) ||
      inv.customer.phone.toLowerCase().includes(q);
    return matchesStatus && matchesSearch;
  });

  if (mode === 'preview') {
    return (
      <div className="space-y-5">
        <div className="flex flex-wrap items-center justify-between gap-3">
          <button
            onClick={() => setMode('list')}
            className="inline-flex items-center gap-2 px-4 py-2 rounded-xl bg-white/5 hover:bg-white/10 text-sm text-neutral-200 border border-white/10 cursor-pointer"
          >
            <ArrowLeft className="w-4 h-4" />
            <span>Back to Invoices</span>
          </button>

          <div className="flex flex-wrap items-center gap-2.5">
            <button
              onClick={() => setMode('edit')}
              className="inline-flex items-center gap-2 px-4 py-2 rounded-xl bg-white/5 hover:bg-white/10 text-sm text-neutral-200 border border-white/10 cursor-pointer"
            >
              <Pencil className="w-4 h-4" />
              <span>Edit</span>
            </button>
            <button
              onClick={() => shareWhatsApp(computedInvoice)}
              className="inline-flex items-center gap-2 px-4 py-2 rounded-xl bg-emerald-600/20 hover:bg-emerald-600/30 text-emerald-300 text-sm font-semibold border border-emerald-500/30 cursor-pointer"
            >
              <MessageSquare className="w-4 h-4" />
              <span>Share on WhatsApp</span>
            </button>
            <button
              onClick={() => window.print()}
              className="inline-flex items-center gap-2 px-5 py-2 rounded-xl bg-emerald-600 hover:bg-emerald-500 text-white text-sm font-semibold cursor-pointer"
            >
              <Printer className="w-4 h-4" />
              <span>Print / Save PDF</span>
            </button>
          </div>
        </div>

        <InvoicePreview invoice={computedInvoice} />
      </div>
    );
  }

  if (mode === 'edit') {
    return (
      <div className="space-y-6">
        <div className="flex flex-wrap items-center justify-between gap-3">
          <button
            onClick={() => setMode('list')}
            className="inline-flex items-center gap-2 px-4 py-2 rounded-xl bg-white/5 hover:bg-white/10 text-sm text-neutral-200 border border-white/10 cursor-pointer"
          >
            <ArrowLeft className="w-4 h-4" />
            <span>Back to Invoices</span>
          </button>

          <button
            type="button"
            onClick={() => setMode('preview')}
            className="inline-flex items-center gap-2 px-4 py-2 rounded-xl bg-amber-500/15 hover:bg-amber-500/25 text-amber-300 text-sm font-semibold border border-amber-500/30 cursor-pointer"
          >
            <Eye className="w-4 h-4" />
            <span>Live A4 Preview</span>
          </button>
        </div>

        {error && (
          <div className="p-3.5 rounded-xl bg-red-500/10 border border-red-500/30 text-red-300 text-sm">
            {error}
          </div>
        )}

        <form onSubmit={handleSave} className="space-y-6">
          {/* Header & Document Info */}
          <div className="p-6 rounded-2xl bg-[#0b1911] border border-emerald-500/20 space-y-4">
            <h2 className="text-base font-semibold text-white">Document Details</h2>
            <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-5 gap-4">
              <div>
                <label className="block text-xs text-neutral-400 mb-1">Invoice Number</label>
                <input
                  required
                  value={draft.invoiceNumber}
                  onChange={(e) => setDraft({ ...draft, invoiceNumber: e.target.value })}
                  className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
                />
              </div>
              <div>
                <label className="block text-xs text-neutral-400 mb-1">Bill Type</label>
                <select
                  value={draft.billType}
                  onChange={(e) =>
                    setDraft({ ...draft, billType: e.target.value as InvoiceBillType })
                  }
                  className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
                >
                  <option value="TAX INVOICE">TAX INVOICE</option>
                  <option value="RETAIL BILL">RETAIL BILL</option>
                  <option value="WHOLESALE ESTIMATE">WHOLESALE ESTIMATE</option>
                  <option value="DELIVERY CHALLAN">DELIVERY CHALLAN</option>
                </select>
              </div>
              <div>
                <label className="block text-xs text-neutral-400 mb-1">Status</label>
                <select
                  value={draft.status}
                  onChange={(e) => setDraft({ ...draft, status: e.target.value as InvoiceStatus })}
                  className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
                >
                  <option value="pending">Pending</option>
                  <option value="paid">Paid</option>
                  <option value="partial">Partial</option>
                  <option value="cancelled">Cancelled</option>
                </select>
              </div>
              <div>
                <label className="block text-xs text-neutral-400 mb-1">Issue Date</label>
                <input
                  type="date"
                  required
                  value={draft.issueDate}
                  onChange={(e) => setDraft({ ...draft, issueDate: e.target.value })}
                  className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
                />
              </div>
              <div>
                <label className="block text-xs text-neutral-400 mb-1">Due Date (Optional)</label>
                <input
                  type="date"
                  value={draft.dueDate}
                  onChange={(e) => setDraft({ ...draft, dueDate: e.target.value })}
                  className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
                />
              </div>
            </div>
          </div>

          {/* Customer & Dispatch */}
          <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
            <div className="p-6 rounded-2xl bg-[#0b1911] border border-emerald-500/20 space-y-4">
              <h2 className="text-base font-semibold text-white">Customer / Billed To</h2>
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                <input
                  required
                  placeholder="Customer / Business Name"
                  value={draft.customer.name}
                  onChange={(e) =>
                    setDraft({ ...draft, customer: { ...draft.customer, name: e.target.value } })
                  }
                  className="px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
                />
                <input
                  placeholder="Phone Number"
                  value={draft.customer.phone}
                  onChange={(e) =>
                    setDraft({ ...draft, customer: { ...draft.customer, phone: e.target.value } })
                  }
                  className="px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
                />
                <input
                  placeholder="Email (Optional)"
                  value={draft.customer.email}
                  onChange={(e) =>
                    setDraft({ ...draft, customer: { ...draft.customer, email: e.target.value } })
                  }
                  className="px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
                />
                <input
                  placeholder="Customer GSTIN (B2B Optional)"
                  value={draft.customer.gstin}
                  onChange={(e) =>
                    setDraft({ ...draft, customer: { ...draft.customer, gstin: e.target.value } })
                  }
                  className="px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
                />
              </div>
              <textarea
                rows={2}
                placeholder="Billing / Delivery Address"
                value={draft.customer.address}
                onChange={(e) =>
                  setDraft({ ...draft, customer: { ...draft.customer, address: e.target.value } })
                }
                className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
              />
            </div>

            <div className="p-6 rounded-2xl bg-[#0b1911] border border-emerald-500/20 space-y-4">
              <h2 className="text-base font-semibold text-white">Dispatch &amp; Payment</h2>
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                <div>
                  <label className="block text-xs text-neutral-400 mb-1">
                    Delivery Zone (Auto-fills fee)
                  </label>
                  <select
                    value=""
                    onChange={(e) => handleZonePick(e.target.value)}
                    className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
                  >
                    <option value="">
                      {draft.dispatch.deliveryZone || 'Select zone from catalog...'}
                    </option>
                    {zones.map((z) => (
                      <option key={z._id} value={z.key}>
                        {z.name.en} (₹{z.baseFee})
                      </option>
                    ))}
                  </select>
                </div>
                <div>
                  <label className="block text-xs text-neutral-400 mb-1">Vehicle Number</label>
                  <input
                    placeholder="AP 05 XX 1234"
                    value={draft.dispatch.vehicleNumber}
                    onChange={(e) =>
                      setDraft({
                        ...draft,
                        dispatch: { ...draft.dispatch, vehicleNumber: e.target.value },
                      })
                    }
                    className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
                  />
                </div>
                <div>
                  <label className="block text-xs text-neutral-400 mb-1">Payment Method</label>
                  <select
                    value={draft.paymentMethod}
                    onChange={(e) => setDraft({ ...draft, paymentMethod: e.target.value })}
                    className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
                  >
                    <option value="UPI / QR">UPI / QR</option>
                    <option value="Cash">Cash</option>
                    <option value="Bank Transfer">Bank Transfer</option>
                    <option value="Credit / Net 15">Credit / Net 15</option>
                  </select>
                </div>
                <div>
                  <label className="block text-xs text-neutral-400 mb-1">UPI ID</label>
                  <input
                    value={draft.upiId}
                    onChange={(e) => setDraft({ ...draft, upiId: e.target.value })}
                    className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
                  />
                </div>
              </div>
            </div>
          </div>

          {/* Line Items */}
          <div className="p-6 rounded-2xl bg-[#0b1911] border border-emerald-500/20 space-y-4">
            <div className="flex items-center justify-between">
              <h2 className="text-base font-semibold text-white">Line Items</h2>
              <button
                type="button"
                onClick={addLineItem}
                className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-xl bg-emerald-600/20 hover:bg-emerald-600/30 text-emerald-300 text-xs font-semibold border border-emerald-500/30 cursor-pointer"
              >
                <Plus className="w-3.5 h-3.5" />
                <span>Add Item</span>
              </button>
            </div>

            <div className="space-y-3">
              {draft.items.map((item, idx) => (
                <div
                  key={idx}
                  className="grid grid-cols-1 md:grid-cols-12 gap-2.5 items-center p-3 rounded-xl bg-black/25 border border-white/5"
                >
                  <div className="md:col-span-3 space-y-1.5">
                    <select
                      value=""
                      onChange={(e) => handleProductPick(idx, e.target.value)}
                      className="w-full px-2.5 py-2 rounded-lg bg-black/40 border border-white/10 text-xs text-emerald-300"
                    >
                      <option value="">Pick from catalog or type custom...</option>
                      <option value="__custom__">✏️ Custom Item (Clear &amp; Type)</option>
                      {products.map((p) => (
                        <option key={p._id} value={p._id}>
                          {p.title.en} ({p.price})
                        </option>
                      ))}
                    </select>
                    <input
                      required
                      placeholder="Item name (or custom item)"
                      value={item.name}
                      onChange={(e) => updateItem(idx, { name: e.target.value })}
                      className="w-full px-2.5 py-2 rounded-lg bg-black/40 border border-white/10 text-xs text-white"
                    />
                    <input
                      placeholder="Custom text / note (e.g. Grade A, 50-pc bag)"
                      value={item.description || ''}
                      onChange={(e) => updateItem(idx, { description: e.target.value })}
                      className="w-full px-2.5 py-1.5 rounded-lg bg-black/30 border border-white/10 text-[11px] text-neutral-300 placeholder:text-neutral-500"
                    />
                  </div>
                  <div className="md:col-span-2">
                    <label className="block text-[10px] text-neutral-500 mb-0.5">HSN</label>
                    <input
                      value={item.hsnCode}
                      onChange={(e) => updateItem(idx, { hsnCode: e.target.value })}
                      className="w-full px-2.5 py-2 rounded-lg bg-black/40 border border-white/10 text-xs text-white"
                    />
                  </div>
                  <div className="md:col-span-2">
                    <label className="block text-[10px] text-neutral-500 mb-0.5">Qty</label>
                    <input
                      type="number"
                      min="0"
                      step="any"
                      value={item.quantity}
                      onChange={(e) => updateItem(idx, { quantity: Number(e.target.value) })}
                      className="w-full px-2.5 py-2 rounded-lg bg-black/40 border border-white/10 text-xs text-white"
                    />
                  </div>
                  <div className="md:col-span-1">
                    <label className="block text-[10px] text-neutral-500 mb-0.5">Unit</label>
                    <input
                      value={item.unit}
                      onChange={(e) => updateItem(idx, { unit: e.target.value })}
                      className="w-full px-2 py-2 rounded-lg bg-black/40 border border-white/10 text-xs text-white"
                    />
                  </div>
                  <div className="md:col-span-2">
                    <label className="block text-[10px] text-neutral-500 mb-0.5">Rate (₹)</label>
                    <input
                      type="number"
                      min="0"
                      step="any"
                      value={item.rate}
                      onChange={(e) => updateItem(idx, { rate: Number(e.target.value) })}
                      className="w-full px-2.5 py-2 rounded-lg bg-black/40 border border-white/10 text-xs text-white"
                    />
                  </div>
                  <div className="md:col-span-1 text-right text-xs font-bold text-emerald-300">
                    ₹{(Number(item.quantity || 0) * Number(item.rate || 0)).toLocaleString('en-IN')}
                  </div>
                  <div className="md:col-span-1 text-right">
                    <button
                      type="button"
                      onClick={() => removeLineItem(idx)}
                      className="p-1.5 rounded-lg text-red-400 hover:bg-red-500/10 cursor-pointer"
                    >
                      <Trash2 className="w-4 h-4" />
                    </button>
                  </div>
                </div>
              ))}
            </div>
          </div>

          {/* Summary & Totals */}
          <div className="p-6 rounded-2xl bg-[#0b1911] border border-emerald-500/20 grid grid-cols-1 lg:grid-cols-2 gap-6">
            <div className="space-y-3">
              <div>
                <label className="block text-xs text-neutral-400 mb-1">Customer Note</label>
                <textarea
                  rows={2}
                  value={draft.notes}
                  onChange={(e) => setDraft({ ...draft, notes: e.target.value })}
                  className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-xs text-white"
                />
              </div>
              <div>
                <label className="block text-xs text-neutral-400 mb-1">Terms &amp; Conditions</label>
                <textarea
                  rows={2}
                  value={draft.terms}
                  onChange={(e) => setDraft({ ...draft, terms: e.target.value })}
                  className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-xs text-white"
                />
              </div>
            </div>

            <div className="space-y-3">
              <div className="grid grid-cols-2 sm:grid-cols-4 gap-3">
                <div>
                  <label className="block text-[11px] text-neutral-400 mb-1">Discount (%)</label>
                  <input
                    type="number"
                    min="0"
                    max="100"
                    value={draft.discountPercent}
                    onChange={(e) =>
                      setDraft({ ...draft, discountPercent: Number(e.target.value) })
                    }
                    className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
                  />
                </div>
                <div>
                  <label className="block text-[11px] text-neutral-400 mb-1">Delivery (₹)</label>
                  <input
                    type="number"
                    min="0"
                    value={draft.deliveryCharge}
                    onChange={(e) =>
                      setDraft({ ...draft, deliveryCharge: Number(e.target.value) })
                    }
                    className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
                  />
                </div>
                <div>
                  <label className="block text-[11px] text-neutral-400 mb-1">GST (%)</label>
                  <input
                    type="number"
                    min="0"
                    max="28"
                    value={draft.taxPercent}
                    onChange={(e) => setDraft({ ...draft, taxPercent: Number(e.target.value) })}
                    className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
                  />
                </div>
                <div>
                  <label className="block text-[11px] text-neutral-400 mb-1">Paid (₹)</label>
                  <input
                    type="number"
                    min="0"
                    value={draft.amountPaid}
                    onChange={(e) => setDraft({ ...draft, amountPaid: Number(e.target.value) })}
                    className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
                  />
                </div>
              </div>

              <div className="p-4 rounded-xl bg-black/30 border border-white/10 flex flex-wrap items-center justify-between gap-4">
                <div>
                  <div className="text-xs text-neutral-400">Grand Total</div>
                  <div className="text-2xl font-extrabold text-emerald-300">
                    ₹{computedInvoice.grandTotal.toLocaleString('en-IN')}
                  </div>
                </div>
                <div className="text-right">
                  <div className="text-xs text-neutral-400">Balance Due</div>
                  <div className="text-lg font-bold text-amber-300">
                    ₹{computedInvoice.balanceDue.toLocaleString('en-IN')}
                  </div>
                </div>
              </div>

              <button
                type="submit"
                disabled={saving}
                className="w-full py-3 rounded-xl bg-emerald-600 hover:bg-emerald-500 text-white font-bold text-sm flex items-center justify-center gap-2 cursor-pointer disabled:opacity-50"
              >
                <Check className="w-4 h-4" />
                <span>{saving ? 'Saving Invoice...' : 'Save & Preview Invoice'}</span>
              </button>
            </div>
          </div>
        </form>
      </div>
    );
  }

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
        <div>
          <h1 className="text-2xl font-bold text-white flex items-center gap-2.5">
            <Receipt className="w-6 h-6 text-emerald-400" />
            <span>Invoices &amp; Bill Generator</span>
          </h1>
          <p className="text-sm text-neutral-400 mt-1">
            Create branded KSR Coconuts™ tax invoices, retail bills, and wholesale estimates.
          </p>
        </div>

        <button
          onClick={openCreate}
          className="inline-flex items-center gap-2 px-4 py-2.5 rounded-xl bg-emerald-600 hover:bg-emerald-500 text-white text-sm font-semibold cursor-pointer w-fit"
        >
          <Plus className="w-4 h-4" />
          <span>New Invoice / Bill</span>
        </button>
      </div>

      {error && (
        <div className="p-3.5 rounded-xl bg-red-500/10 border border-red-500/30 text-red-300 text-sm">
          {error}
        </div>
      )}

      {/* Search & Filter */}
      <div className="flex flex-col sm:flex-row gap-3 justify-between">
        <input
          value={search}
          onChange={(e) => setSearch(e.target.value)}
          placeholder="Search invoice #, customer name, or phone..."
          className="w-full sm:max-w-xs px-3.5 py-2 rounded-xl bg-[#0b1911] border border-white/10 text-sm text-white"
        />
        <div className="flex flex-wrap gap-2">
          {(['all', 'paid', 'pending', 'partial', 'cancelled'] as const).map((s) => (
            <button
              key={s}
              onClick={() => setStatusFilter(s)}
              className={`px-3 py-1.5 rounded-xl text-xs font-semibold capitalize cursor-pointer ${
                statusFilter === s
                  ? 'bg-emerald-500/20 text-emerald-300 border border-emerald-500/30'
                  : 'bg-white/5 text-neutral-400 hover:text-white'
              }`}
            >
              {s}
            </button>
          ))}
        </div>
      </div>

      {loading ? (
        <div className="text-sm text-neutral-400">Loading invoices...</div>
      ) : filteredInvoices.length === 0 ? (
        <div className="p-8 rounded-2xl bg-[#0b1911] border border-white/10 text-center text-sm text-neutral-400">
          No invoices found. Click &quot;New Invoice / Bill&quot; to generate your first branded bill.
        </div>
      ) : (
        <div className="overflow-x-auto rounded-2xl border border-emerald-500/15 bg-[#0b1911]">
          <table className="w-full text-left text-sm">
            <thead className="bg-black/25 text-xs uppercase text-neutral-400">
              <tr>
                <th className="px-4 py-3">Invoice #</th>
                <th className="px-4 py-3">Customer</th>
                <th className="px-4 py-3">Type</th>
                <th className="px-4 py-3">Total</th>
                <th className="px-4 py-3">Status</th>
                <th className="px-4 py-3 text-right">Actions</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-white/5">
              {filteredInvoices.map((inv) => (
                <tr key={inv._id} className="hover:bg-white/[0.02]">
                  <td className="px-4 py-3">
                    <div className="font-bold text-white">{inv.invoiceNumber}</div>
                    <div className="text-xs text-neutral-400">{inv.issueDate}</div>
                  </td>
                  <td className="px-4 py-3">
                    <div className="font-medium text-white">{inv.customer.name}</div>
                    <div className="text-xs text-neutral-400">{inv.customer.phone}</div>
                  </td>
                  <td className="px-4 py-3 text-xs text-neutral-300">{inv.billType}</td>
                  <td className="px-4 py-3 font-bold text-emerald-300">
                    ₹{Number(inv.grandTotal || 0).toLocaleString('en-IN')}
                  </td>
                  <td className="px-4 py-3">
                    <span className="text-[11px] uppercase px-2.5 py-0.5 rounded-full bg-white/5 border border-white/10 text-neutral-200">
                      {inv.status}
                    </span>
                  </td>
                  <td className="px-4 py-3 text-right space-x-1">
                    <button
                      onClick={() => openPreview(inv)}
                      className="p-1.5 rounded-lg text-emerald-300 hover:bg-emerald-500/10 cursor-pointer"
                      title="Preview & Print"
                    >
                      <Printer className="w-4 h-4" />
                    </button>
                    <button
                      onClick={() => openEdit(inv)}
                      className="p-1.5 rounded-lg text-neutral-400 hover:text-white hover:bg-white/5 cursor-pointer"
                      title="Edit"
                    >
                      <Pencil className="w-4 h-4" />
                    </button>
                    <button
                      onClick={() => handleDelete(inv._id)}
                      className="p-1.5 rounded-lg text-red-400 hover:bg-red-500/10 cursor-pointer"
                      title="Delete"
                    >
                      <Trash2 className="w-4 h-4" />
                    </button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
    </div>
  );
}
