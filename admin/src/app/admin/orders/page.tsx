'use client';

import React, { useEffect, useState, useCallback } from 'react';
import { ShoppingBag, Plus, FileText, Truck, RotateCcw, X } from 'lucide-react';
import { apiFetch } from '@/lib/api-client';

interface OrderItem {
  productSlug: string;
  productName: string;
  variant: string;
  quantity: number;
  unitPrice: number;
  total: number;
}

interface OrderDoc {
  _id: string;
  orderNumber: string;
  source: string;
  customerName: string;
  customerPhone: string;
  deliveryAddress: string;
  pinCode: string;
  deliveryZone: string;
  assignedDriver: string;
  deliveryStatus: 'unassigned' | 'assigned' | 'out_for_delivery' | 'delivered';
  items: OrderItem[];
  totalAmount: number;
  paymentStatus: 'pending' | 'paid' | 'refunded' | 'partial_refund';
  refundAmount: number;
  refundReason: string;
  status: 'pending' | 'confirmed' | 'processing' | 'dispatched' | 'completed' | 'cancelled';
  invoiceId: string;
  createdAt: string;
}

export default function AdminOrdersPage() {
  const [orders, setOrders] = useState<OrderDoc[]>([]);
  const [filter, setFilter] = useState<'all' | OrderDoc['status']>('all');
  const [loading, setLoading] = useState(true);
  const [showCreate, setShowCreate] = useState(false);
  const [customerName, setCustomerName] = useState('');
  const [customerPhone, setCustomerPhone] = useState('');
  const [deliveryAddress, setDeliveryAddress] = useState('');
  const [pinCode, setPinCode] = useState('');
  const [productName, setProductName] = useState('Fresh Tender Coconut');
  const [quantity, setQuantity] = useState(25);
  const [unitPrice, setUnitPrice] = useState(35);
  const [msg, setMsg] = useState('');
  const [error, setError] = useState('');

  const load = useCallback(async (signal?: AbortSignal) => {
    try {
      const data = await apiFetch<{ items: OrderDoc[] }>('/api/admin/orders', { signal });
      setOrders(data.items || []);
      setError('');
    } catch (err) {
      if (err instanceof DOMException && err.name === 'AbortError') return;
      setError(err instanceof Error ? err.message : 'Failed to load orders');
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    const controller = new AbortController();
    void Promise.resolve().then(() => load(controller.signal));
    return () => controller.abort();
  }, [load]);

  const handleCreate = async (e: React.FormEvent) => {
    e.preventDefault();
    setError('');
    setMsg('');
    const total = Math.max(1, quantity) * Math.max(0, unitPrice);
    try {
      const data = await apiFetch<{ item: OrderDoc }>('/api/admin/orders', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          customerName,
          customerPhone,
          deliveryAddress,
          pinCode,
          items: [{ productSlug: '', productName, variant: '', quantity, unitPrice, total }],
          subtotal: total,
          totalAmount: total,
        }),
      });
      setOrders((prev) => [data.item, ...prev]);
      setShowCreate(false);
      setCustomerName('');
      setCustomerPhone('');
      setDeliveryAddress('');
      setPinCode('');
      setMsg(`Order ${data.item.orderNumber} created.`);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to create order');
    }
  };

  const patchOrder = async (id: string, body: Record<string, unknown>, successText?: string) => {
    setError('');
    setMsg('');
    try {
      const data = await apiFetch<{ item: OrderDoc }>(`/api/admin/orders/${id}`, {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(body),
      });
      setOrders((prev) => prev.map((o) => (o._id === id ? data.item : o)));
      if (successText) setMsg(successText);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Update failed');
    }
  };

  const handleRefund = async (order: OrderDoc) => {
    const amountStr = prompt(`Refund amount for ${order.orderNumber} (max ₹${order.totalAmount}):`, String(order.totalAmount));
    if (!amountStr) return;
    const refundAmount = Number(amountStr);
    if (!Number.isFinite(refundAmount) || refundAmount <= 0) return;
    const refundReason = prompt('Refund reason:', 'Customer cancellation / quality issue') || 'Refund issued';
    await patchOrder(
      order._id,
      {
        status: 'cancelled',
        paymentStatus: refundAmount >= order.totalAmount ? 'refunded' : 'partial_refund',
        refundAmount,
        refundReason,
      },
      `Refund of ₹${refundAmount} recorded for ${order.orderNumber}.`
    );
  };

  const filtered = filter === 'all' ? orders : orders.filter((o) => o.status === filter);

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl font-bold text-white flex items-center gap-2">
            <ShoppingBag className="w-6 h-6 text-emerald-400" />
            Order Management
          </h1>
          <p className="text-sm text-neutral-400 mt-1">
            Confirm, process, dispatch, complete, cancel/refund orders, and generate invoices.
          </p>
        </div>
        <button
          onClick={() => setShowCreate(true)}
          className="inline-flex items-center gap-2 px-4 py-2.5 rounded-xl bg-emerald-600 hover:bg-emerald-500 text-white text-sm font-semibold cursor-pointer"
        >
          <Plus className="w-4 h-4" />
          <span>New Order</span>
        </button>
      </div>

      {error && <div className="p-3.5 rounded-xl bg-red-500/10 border border-red-500/30 text-red-300 text-sm">{error}</div>}
      {msg && <div className="p-3.5 rounded-xl bg-emerald-500/10 border border-emerald-500/30 text-emerald-300 text-sm">{msg}</div>}

      <div className="flex flex-wrap gap-2">
        {(['all', 'pending', 'confirmed', 'processing', 'dispatched', 'completed', 'cancelled'] as const).map((s) => (
          <button
            key={s}
            onClick={() => setFilter(s)}
            className={`px-3 py-1.5 rounded-xl text-xs font-semibold capitalize cursor-pointer ${
              filter === s ? 'bg-emerald-500/20 text-emerald-300 border border-emerald-500/30' : 'bg-white/5 text-neutral-400 hover:text-white'
            }`}
          >
            {s}
          </button>
        ))}
      </div>

      {showCreate && (
        <form onSubmit={handleCreate} className="p-5 rounded-2xl bg-[#0b1911] border border-emerald-500/25 space-y-4">
          <div className="flex items-center justify-between">
            <h2 className="text-sm font-bold text-white">Create Order</h2>
            <button type="button" onClick={() => setShowCreate(false)} className="text-neutral-400 hover:text-white"><X className="w-4 h-4" /></button>
          </div>
          <div className="grid grid-cols-1 md:grid-cols-4 gap-3">
            <input required value={customerName} onChange={(e) => setCustomerName(e.target.value)} placeholder="Customer Name" className="px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white" />
            <input required value={customerPhone} onChange={(e) => setCustomerPhone(e.target.value)} placeholder="Phone" className="px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white" />
            <input value={deliveryAddress} onChange={(e) => setDeliveryAddress(e.target.value)} placeholder="Delivery Address" className="px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white" />
            <input value={pinCode} onChange={(e) => setPinCode(e.target.value)} placeholder="PIN Code" className="px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white" />
          </div>
          <div className="grid grid-cols-1 md:grid-cols-4 gap-3 items-center">
            <input required value={productName} onChange={(e) => setProductName(e.target.value)} placeholder="Product" className="px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white" />
            <input type="number" min={1} value={quantity} onChange={(e) => setQuantity(Number(e.target.value))} placeholder="Qty" className="px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white" />
            <input type="number" min={0} value={unitPrice} onChange={(e) => setUnitPrice(Number(e.target.value))} placeholder="Unit Price" className="px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white" />
            <button type="submit" className="px-4 py-2 rounded-xl bg-emerald-600 hover:bg-emerald-500 text-white text-sm font-semibold cursor-pointer">
              Save Order (₹{quantity * unitPrice})
            </button>
          </div>
        </form>
      )}

      {loading ? (
        <div className="text-sm text-neutral-400">Loading orders...</div>
      ) : filtered.length === 0 ? (
        <div className="p-8 rounded-2xl bg-[#0b1911] border border-white/10 text-center text-sm text-neutral-400">
          No orders found.
        </div>
      ) : (
        <div className="space-y-3">
          {filtered.map((o) => (
            <div key={o._id} className="p-5 rounded-2xl bg-[#0b1911] border border-emerald-500/15 space-y-3">
              <div className="flex flex-col md:flex-row md:items-center justify-between gap-3">
                <div>
                  <div className="flex flex-wrap items-center gap-2">
                    <span className="font-bold text-white">{o.orderNumber}</span>
                    <span className="text-xs px-2 py-0.5 rounded-full bg-emerald-500/15 text-emerald-300 font-semibold">
                      ₹{o.totalAmount.toLocaleString('en-IN')}
                    </span>
                    <span className="text-[11px] uppercase px-2 py-0.5 rounded-full bg-white/5 text-neutral-300">
                      {o.paymentStatus}
                    </span>
                    {o.refundAmount > 0 && (
                      <span className="text-[11px] px-2 py-0.5 rounded-full bg-red-500/15 text-red-300">
                        Refunded ₹{o.refundAmount}
                      </span>
                    )}
                  </div>
                  <div className="text-xs text-neutral-400 mt-1">
                    {o.customerName} {o.customerPhone ? `• ${o.customerPhone}` : ''} {o.deliveryAddress ? `• ${o.deliveryAddress}` : ''} {o.pinCode ? `(${o.pinCode})` : ''}
                  </div>
                </div>

                <div className="flex flex-wrap items-center gap-2">
                  <select
                    value={o.status}
                    onChange={(e) => void patchOrder(o._id, { status: e.target.value })}
                    className="px-2.5 py-1.5 rounded-lg bg-black/30 border border-white/10 text-xs text-white"
                  >
                    <option value="pending">Pending</option>
                    <option value="confirmed">Confirmed</option>
                    <option value="processing">Processing</option>
                    <option value="dispatched">Dispatched</option>
                    <option value="completed">Completed</option>
                    <option value="cancelled">Cancelled</option>
                  </select>

                  <select
                    value={o.deliveryStatus}
                    onChange={(e) => void patchOrder(o._id, { deliveryStatus: e.target.value })}
                    className="px-2.5 py-1.5 rounded-lg bg-black/30 border border-white/10 text-xs text-white"
                  >
                    <option value="unassigned">Unassigned</option>
                    <option value="assigned">Assigned</option>
                    <option value="out_for_delivery">Out for Delivery</option>
                    <option value="delivered">Delivered</option>
                  </select>

                  <button
                    onClick={() => {
                      const driver = prompt('Assign driver / contact:', o.assignedDriver || '');
                      if (driver !== null) void patchOrder(o._id, { assignedDriver: driver, deliveryStatus: driver ? 'assigned' : 'unassigned' });
                    }}
                    className="inline-flex items-center gap-1 px-2.5 py-1.5 rounded-lg bg-white/5 hover:bg-white/10 text-xs text-neutral-200 cursor-pointer"
                  >
                    <Truck className="w-3.5 h-3.5" />
                    <span>{o.assignedDriver || 'Assign Driver'}</span>
                  </button>

                  <button
                    onClick={() => void patchOrder(o._id, { generateInvoice: true }, `Invoice generated for ${o.orderNumber}.`)}
                    className="inline-flex items-center gap-1 px-2.5 py-1.5 rounded-lg bg-emerald-500/15 hover:bg-emerald-500/25 text-xs text-emerald-300 cursor-pointer"
                  >
                    <FileText className="w-3.5 h-3.5" />
                    <span>{o.invoiceId ? 'Invoiced' : 'Generate Invoice'}</span>
                  </button>

                  {o.status !== 'cancelled' && (
                    <button
                      onClick={() => void handleRefund(o)}
                      className="inline-flex items-center gap-1 px-2.5 py-1.5 rounded-lg bg-red-500/15 hover:bg-red-500/25 text-xs text-red-300 cursor-pointer"
                    >
                      <RotateCcw className="w-3.5 h-3.5" />
                      <span>Cancel / Refund</span>
                    </button>
                  )}
                </div>
              </div>
            </div>
          ))}
        </div>
      )}
    </div>
  );
}
