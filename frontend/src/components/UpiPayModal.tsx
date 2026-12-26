'use client';

import React, { useState, useMemo } from 'react';
import { X, QrCode, Copy, Check, Smartphone, CheckCircle2, MessageSquare, CreditCard } from 'lucide-react';
import { useApp } from '@/context/AppContext';
import { UpiQrCode, buildUpiUri } from '@/components/UpiQrCode';

function loadCashfreeSdk(): Promise<void> {
  return new Promise((resolve, reject) => {
    if (typeof window === 'undefined') return reject(new Error('No window'));
    if ((window as unknown as { Cashfree?: unknown }).Cashfree) {
      resolve();
      return;
    }
    const existing = document.querySelector('script[data-cashfree-sdk="v3"]');
    if (existing) {
      existing.addEventListener('load', () => resolve());
      existing.addEventListener('error', () => reject(new Error('Failed to load Cashfree SDK')));
      return;
    }
    const s = document.createElement('script');
    s.src = 'https://sdk.cashfree.com/js/v3/cashfree.js';
    s.async = true;
    s.setAttribute('data-cashfree-sdk', 'v3');
    s.onload = () => resolve();
    s.onerror = () => reject(new Error('Failed to load Cashfree SDK'));
    document.head.appendChild(s);
  });
}

function parsePrice(priceLabel: string): number {
  const m = priceLabel.match(/(\d+(?:\.\d+)?)/);
  return m ? Number(m[1]) : 0;
}

export function UpiPayModal({
  isOpen,
  onClose,
  initialSlug,
}: {
  isOpen: boolean;
  onClose: () => void;
  initialSlug?: string;
}) {
  const { language, siteData } = useApp();
  const products = siteData.products.filter((p) => parsePrice(p.price) > 0);

  const [selectedSlug, setSelectedSlug] = useState(
    initialSlug || products[0]?.slug || 'tender'
  );
  const [quantity, setQuantity] = useState(10);
  const [step, setStep] = useState<'select' | 'pay' | 'done'>('select');
  const [customerName, setCustomerName] = useState('');
  const [customerPhone, setCustomerPhone] = useState('');
  const [utrNumber, setUtrNumber] = useState('');
  const [copied, setCopied] = useState(false);
  const [submitting, setSubmitting] = useState(false);
  const [cashfreeLoading, setCashfreeLoading] = useState(false);
  const [cashfreeError, setCashfreeError] = useState('');
  const [orderRef] = useState(() => `KSR${Date.now().toString().slice(-6)}`);

  const selectedProduct = useMemo(
    () => products.find((p) => p.slug === selectedSlug) || products[0],
    [products, selectedSlug]
  );

  if (!isOpen || !selectedProduct) return null;

  const unitPrice = parsePrice(selectedProduct.price);
  const totalAmount = Math.max(1, quantity) * unitPrice;
  const upiId = siteData.settings.upi?.upiId || '9989152333@ybl';
  const payeeName = siteData.settings.upi?.payeeName || 'KSR COCONUTS';
  const productTitle = selectedProduct.title[language] || selectedProduct.title.en;

  const upiUri = buildUpiUri({
    upiId,
    payeeName,
    amount: totalAmount,
    note: `${orderRef} ${productTitle} x${quantity}`,
  });

  const handleCopyUpi = () => {
    navigator.clipboard?.writeText(upiId);
    setCopied(true);
    setTimeout(() => setCopied(false), 1800);
  };

  const waPhone = siteData.settings.whatsapp?.phoneNumber || '919989152333';
  const waConfirmUrl = `https://wa.me/${waPhone}?text=${encodeURIComponent(
    `✅ *PAYMENT SUCCESSFUL* — 🌴 KSR COCONUTS™\n\n• *Order Ref:* ${orderRef}\n• *Product:* ${selectedProduct.title.en}\n• *Quantity:* ${quantity}\n• *Amount Paid:* ₹${totalAmount.toLocaleString('en-IN')}\n• *Paid To UPI:* ${upiId}${
      utrNumber ? `\n• *UTR / Transaction Ref:* ${utrNumber}` : ''
    }\n• *Customer:* ${customerName || 'Storefront Customer'}\n• *Phone:* ${customerPhone || 'N/A'}\n\nPlease verify and confirm my order.`
  )}`;

  const handlePayCashfree = async () => {
    setCashfreeError('');
    if (!customerName.trim() || customerPhone.replace(/[^0-9]/g, '').length < 10) {
      setCashfreeError('Please enter your Name and 10-digit Phone Number first.');
      return;
    }
    setCashfreeLoading(true);
    try {
      const res = await fetch('/api/public/cashfree/create-order', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          orderRef,
          productSlug: selectedProduct.slug,
          productName: selectedProduct.title.en,
          unitPrice,
          quantity,
          totalAmount,
          customerName: customerName.trim(),
          customerPhone: customerPhone.trim(),
        }),
      });
      const data = await res.json();
      if (!res.ok || !data.configured || !data.paymentSessionId) {
        setCashfreeError(data.error || 'Cashfree unavailable or slow — please use UPI QR or WhatsApp below.');
        return;
      }

      await loadCashfreeSdk();
      const CashfreeCtor = (window as unknown as {
        Cashfree?: (opts: { mode: string }) => {
          checkout: (opts: { paymentSessionId: string; redirectTarget: string }) => Promise<unknown>;
        };
      }).Cashfree;
      if (!CashfreeCtor) {
        setCashfreeError('Cashfree SDK failed to initialize. Use UPI QR or WhatsApp below.');
        return;
      }
      const cf = CashfreeCtor({ mode: data.env === 'PRODUCTION' ? 'production' : 'sandbox' });
      await cf.checkout({
        paymentSessionId: data.paymentSessionId,
        redirectTarget: '_modal',
      });

      const verifyRes = await fetch('/api/public/cashfree/verify', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ orderId: data.orderId }),
      });
      const verifyData = await verifyRes.json();
      if (verifyData.paid) {
        setUtrNumber(data.orderId);
        setStep('done');
      } else {
        setCashfreeError('Payment not completed yet. You can retry Cashfree or use UPI QR / WhatsApp below.');
      }
    } catch {
      setCashfreeError('Cashfree gateway is slow or unreachable — please use UPI QR or WhatsApp below.');
    } finally {
      setCashfreeLoading(false);
    }
  };

  const handleConfirmPaid = async (e: React.FormEvent) => {
    e.preventDefault();
    setSubmitting(true);
    try {
      await fetch('/api/public/payments', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          orderRef,
          productSlug: selectedProduct.slug,
          productName: selectedProduct.title.en,
          unitPrice,
          quantity,
          totalAmount,
          upiId,
          customerName: customerName || 'Storefront Customer',
          customerPhone,
          utrNumber,
        }),
      });
      setStep('done');
      window.open(waConfirmUrl, '_blank', 'noopener,noreferrer');
    } finally {
      setSubmitting(false);
    }
  };

  const resetAndClose = () => {
    setStep('select');
    setUtrNumber('');
    onClose();
  };

  return (
    <div className="fixed inset-0 z-[70] flex items-center justify-center p-4 bg-black/75 backdrop-blur-md">
      <div className="relative w-full max-w-md rounded-3xl bg-[#0b1911] border border-emerald-500/30 p-6 sm:p-7 text-neutral-100 shadow-2xl max-h-[92vh] overflow-y-auto">
        <button
          onClick={resetAndClose}
          className="absolute top-4 right-4 p-2 rounded-full bg-white/5 hover:bg-white/10 text-neutral-400 hover:text-white cursor-pointer"
          aria-label="Close UPI checkout"
        >
          <X className="w-4 h-4" />
        </button>

        {step === 'select' && (
          <div className="space-y-5">
            <div className="flex items-center gap-2.5">
              <div className="w-10 h-10 rounded-xl bg-emerald-500/15 border border-emerald-500/30 flex items-center justify-center text-emerald-400">
                <QrCode className="w-5 h-5" />
              </div>
              <div>
                <h2 className="text-lg font-bold text-white">Direct UPI Checkout</h2>
                <p className="text-xs text-neutral-400">0% fee • Instant transfer to {upiId}</p>
              </div>
            </div>

            <div>
              <label className="block text-xs text-neutral-400 mb-1.5">Select Product</label>
              <select
                value={selectedProduct.slug}
                onChange={(e) => setSelectedSlug(e.target.value)}
                className="w-full px-3.5 py-2.5 rounded-xl bg-black/35 border border-white/10 text-sm text-white"
              >
                {products.map((p) => (
                  <option key={p.slug} value={p.slug}>
                    {p.title[language] || p.title.en} — {p.price}
                  </option>
                ))}
              </select>
            </div>

            <div>
              <label className="block text-xs text-neutral-400 mb-1.5">Select Quantity</label>
              <div className="flex items-center gap-3">
                <button
                  type="button"
                  onClick={() => setQuantity((q) => Math.max(1, q - 1))}
                  className="w-11 h-11 rounded-xl bg-white/5 hover:bg-white/10 border border-white/10 text-lg font-bold cursor-pointer"
                >
                  -
                </button>
                <input
                  type="number"
                  min={1}
                  value={quantity}
                  onChange={(e) => setQuantity(Math.max(1, Number(e.target.value) || 1))}
                  className="flex-1 text-center py-2.5 rounded-xl bg-black/35 border border-white/10 text-base font-bold text-white"
                />
                <button
                  type="button"
                  onClick={() => setQuantity((q) => q + 1)}
                  className="w-11 h-11 rounded-xl bg-white/5 hover:bg-white/10 border border-white/10 text-lg font-bold cursor-pointer"
                >
                  +
                </button>
              </div>
            </div>

            <div className="p-4 rounded-2xl bg-emerald-500/10 border border-emerald-500/25 flex items-center justify-between">
              <div>
                <div className="text-xs text-emerald-300/80">Total Payable</div>
                <div className="text-xs text-neutral-400">
                  {quantity} × ₹{unitPrice}
                </div>
              </div>
              <div className="text-2xl font-extrabold text-emerald-300">
                ₹{totalAmount.toLocaleString('en-IN')}
              </div>
            </div>

            <button
              type="button"
              onClick={() => setStep('pay')}
              className="w-full py-3 rounded-2xl bg-emerald-600 hover:bg-emerald-500 text-white font-bold text-sm cursor-pointer transition-colors"
            >
              Proceed to Pay ₹{totalAmount.toLocaleString('en-IN')}
            </button>
          </div>
        )}

        {step === 'pay' && (
          <form onSubmit={handleConfirmPaid} className="space-y-4">
            <div className="text-center">
              <div className="text-xs font-semibold uppercase tracking-wider text-emerald-400">
                Scan &amp; Pay ₹{totalAmount.toLocaleString('en-IN')}
              </div>
              <div className="text-xs text-neutral-400 mt-0.5">
                {productTitle} × {quantity}
              </div>
            </div>

            <div className="flex flex-col items-center gap-3">
              <UpiQrCode upiUri={upiUri} size={185} />

              <div className="flex items-center gap-2 text-xs bg-black/35 border border-white/10 px-3 py-1.5 rounded-full">
                <span className="font-mono text-emerald-300">{upiId}</span>
                <button
                  type="button"
                  onClick={handleCopyUpi}
                  className="text-neutral-300 hover:text-white cursor-pointer"
                  title="Copy UPI ID"
                >
                  {copied ? <Check className="w-3.5 h-3.5 text-emerald-400" /> : <Copy className="w-3.5 h-3.5" />}
                </button>
              </div>

              <a
                href={upiUri}
                className="w-full py-2.5 px-4 rounded-xl bg-white/10 hover:bg-white/15 border border-white/15 text-xs font-semibold text-white flex items-center justify-center gap-2"
              >
                <Smartphone className="w-4 h-4 text-emerald-400" />
                <span>Open GPay / PhonePe / Paytm</span>
              </a>
            </div>

            <div className="space-y-2.5 pt-2 border-t border-white/10">
              <input
                required
                placeholder="Your Name"
                value={customerName}
                onChange={(e) => setCustomerName(e.target.value)}
                className="w-full px-3 py-2 rounded-xl bg-black/35 border border-white/10 text-xs text-white"
              />
              <div className="grid grid-cols-2 gap-2">
                <input
                  required
                  placeholder="Phone Number"
                  value={customerPhone}
                  onChange={(e) => setCustomerPhone(e.target.value)}
                  className="px-3 py-2 rounded-xl bg-black/35 border border-white/10 text-xs text-white"
                />
                <input
                  placeholder="UTR / Ref # (for UPI QR)"
                  value={utrNumber}
                  onChange={(e) => setUtrNumber(e.target.value)}
                  className="px-3 py-2 rounded-xl bg-black/35 border border-white/10 text-xs text-white"
                />
              </div>
            </div>

            <div className="space-y-2">
              <button
                type="button"
                disabled={cashfreeLoading}
                onClick={handlePayCashfree}
                className="w-full py-2.5 px-4 rounded-xl bg-indigo-600 hover:bg-indigo-500 disabled:opacity-50 text-xs font-bold text-white flex items-center justify-center gap-2 cursor-pointer transition-colors"
              >
                <CreditCard className="w-4 h-4" />
                <span>
                  {cashfreeLoading
                    ? 'Connecting Cashfree...'
                    : `Pay Online via Cashfree (UPI / Cards) • ₹${totalAmount.toLocaleString('en-IN')}`}
                </span>
              </button>
              {cashfreeError && (
                <p className="text-[11px] text-amber-300 bg-amber-500/10 border border-amber-500/25 rounded-lg px-2.5 py-1.5">
                  {cashfreeError}
                </p>
              )}
            </div>

            <div className="flex gap-2">
              <button
                type="button"
                onClick={() => setStep('select')}
                className="px-4 py-2.5 rounded-xl bg-white/5 text-xs text-neutral-300 cursor-pointer"
              >
                Back
              </button>
              <button
                type="submit"
                disabled={submitting}
                className="flex-1 py-2.5 rounded-xl bg-emerald-600 hover:bg-emerald-500 text-white font-bold text-xs cursor-pointer disabled:opacity-50"
              >
                {submitting ? 'Confirming...' : 'I Have Paid — Confirm Order'}
              </button>
            </div>
          </form>
        )}

        {step === 'done' && (
          <div className="text-center space-y-4 py-3">
            <div className="w-14 h-14 mx-auto rounded-2xl bg-emerald-500/15 border border-emerald-500/30 flex items-center justify-center text-emerald-400">
              <CheckCircle2 className="w-8 h-8" />
            </div>
            <div>
              <h3 className="text-lg font-bold text-white">Payment Submitted!</h3>
              <p className="text-xs text-neutral-400 mt-1">
                Ref <span className="font-mono text-emerald-300">{orderRef}</span> • ₹
                {totalAmount.toLocaleString('en-IN')} to {upiId}
              </p>
            </div>
            <a
              href={waConfirmUrl}
              target="_blank"
              rel="noopener noreferrer"
              className="w-full py-2.5 px-4 rounded-xl bg-emerald-600 hover:bg-emerald-500 text-white text-xs font-bold flex items-center justify-center gap-2"
            >
              <MessageSquare className="w-4 h-4" />
              <span>Send Payment Successful Msg on WhatsApp</span>
            </a>
            <button
              type="button"
              onClick={resetAndClose}
              className="w-full py-2 rounded-xl bg-white/5 text-xs text-neutral-300 cursor-pointer"
            >
              Done
            </button>
          </div>
        )}
      </div>
    </div>
  );
}
