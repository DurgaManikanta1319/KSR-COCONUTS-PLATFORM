'use client';

import React from 'react';
import type { IInvoice } from '@/types/invoice';
import { UpiQrCode, buildUpiUri } from '@/components/UpiQrCode';

function numberToIndianWords(num: number): string {
  const rounded = Math.round(num);
  if (rounded === 0) return 'Zero Rupees Only';

  const ones = [
    '',
    'One',
    'Two',
    'Three',
    'Four',
    'Five',
    'Six',
    'Seven',
    'Eight',
    'Nine',
    'Ten',
    'Eleven',
    'Twelve',
    'Thirteen',
    'Fourteen',
    'Fifteen',
    'Sixteen',
    'Seventeen',
    'Eighteen',
    'Nineteen',
  ];
  const tens = ['', '', 'Twenty', 'Thirty', 'Forty', 'Fifty', 'Sixty', 'Seventy', 'Eighty', 'Ninety'];

  const twoDigits = (n: number): string => {
    if (n < 20) return ones[n];
    return `${tens[Math.floor(n / 10)]}${n % 10 ? ' ' + ones[n % 10] : ''}`.trim();
  };

  const threeDigits = (n: number): string => {
    const h = Math.floor(n / 100);
    const rem = n % 100;
    return `${h ? ones[h] + ' Hundred' : ''}${rem ? (h ? ' ' : '') + twoDigits(rem) : ''}`.trim();
  };

  let n = rounded;
  const parts: string[] = [];

  const crore = Math.floor(n / 10000000);
  if (crore) {
    parts.push(`${twoDigits(crore)} Crore`);
    n %= 10000000;
  }
  const lakh = Math.floor(n / 100000);
  if (lakh) {
    parts.push(`${twoDigits(lakh)} Lakh`);
    n %= 100000;
  }
  const thousand = Math.floor(n / 1000);
  if (thousand) {
    parts.push(`${twoDigits(thousand)} Thousand`);
    n %= 1000;
  }
  if (n > 0) {
    parts.push(threeDigits(n));
  }

  return `Rupees ${parts.join(' ')} Only`;
}

const STATUS_BADGE: Record<IInvoice['status'], string> = {
  paid: 'bg-emerald-100 text-emerald-800 border-emerald-300',
  pending: 'bg-amber-100 text-amber-800 border-amber-300',
  partial: 'bg-sky-100 text-sky-800 border-sky-300',
  cancelled: 'bg-red-100 text-red-800 border-red-300',
};

export function InvoicePreview({ invoice }: { invoice: IInvoice }) {
  const fmt = (n: number) =>
    `₹${Number(n || 0).toLocaleString('en-IN', {
      minimumFractionDigits: 2,
      maximumFractionDigits: 2,
    })}`;

  return (
    <div
      id="invoice-print-area"
      className="bg-white text-neutral-900 rounded-2xl border border-emerald-900/15 shadow-2xl overflow-hidden max-w-4xl mx-auto font-sans"
    >
      {/* Top Emerald & Gold Brand Header */}
      <div className="bg-gradient-to-r from-[#072214] via-[#0c3520] to-[#072214] text-white px-6 sm:px-8 py-6 border-b-4 border-amber-400">
        <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
          <div className="flex items-center gap-4">
            <div className="w-16 h-16 rounded-2xl overflow-hidden border-2 border-amber-400/70 bg-white flex-shrink-0 shadow-md">
              {/* eslint-disable-next-line @next/next/no-img-element */}
              <img
                src="/logo.jpg"
                alt="KSR Coconuts Logo"
                className="w-full h-full object-cover"
              />
            </div>
            <div>
              <div className="text-xl sm:text-2xl font-extrabold tracking-wide text-white">
                KSR COCONUTS™
              </div>
              <div className="text-xs text-emerald-200 font-medium">
                Direct Farm-to-Door Fresh Coconuts, Copra &amp; Cold-Pressed Oil
              </div>
              <div className="text-[11px] text-neutral-300 mt-1">
                Ethakota, East Godavari, Andhra Pradesh - 533238 | +91 9989152333 | ksrcoconuts@gmail.com
              </div>
            </div>
          </div>

          <div className="sm:text-right">
            <div className="inline-block px-3 py-1 rounded-lg bg-amber-400 text-[#072214] text-xs font-extrabold tracking-widest uppercase">
              {invoice.billType}
            </div>
            <div className="text-sm font-bold text-white mt-2">#{invoice.invoiceNumber}</div>
            <div className="text-[11px] text-emerald-200">
              Issued: {invoice.issueDate}
              {invoice.dueDate ? ` • Due: ${invoice.dueDate}` : ''}
            </div>
          </div>
        </div>
      </div>

      {/* Body */}
      <div className="p-6 sm:p-8 space-y-6">
        {/* Billed To & Dispatch Grid */}
        <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
          <div className="p-4 rounded-xl bg-emerald-50/70 border border-emerald-900/10">
            <div className="text-[10px] font-bold uppercase tracking-widest text-emerald-800 mb-1.5">
              Billed To
            </div>
            <div className="font-bold text-neutral-900 text-base">
              {invoice.customer.name || 'Walk-in / Wholesale Customer'}
            </div>
            {invoice.customer.phone && (
              <div className="text-xs text-neutral-700 mt-1">Phone: {invoice.customer.phone}</div>
            )}
            {invoice.customer.email && (
              <div className="text-xs text-neutral-700">Email: {invoice.customer.email}</div>
            )}
            {invoice.customer.address && (
              <div className="text-xs text-neutral-600 mt-1 whitespace-pre-line">
                {invoice.customer.address}
              </div>
            )}
            {invoice.customer.gstin && (
              <div className="text-xs font-semibold text-emerald-900 mt-1">
                GSTIN: {invoice.customer.gstin}
              </div>
            )}
          </div>

          <div className="p-4 rounded-xl bg-neutral-50 border border-neutral-200 flex flex-col justify-between">
            <div>
              <div className="flex items-center justify-between mb-1.5">
                <span className="text-[10px] font-bold uppercase tracking-widest text-neutral-500">
                  Dispatch &amp; Payment Status
                </span>
                <span
                  className={`text-[10px] font-extrabold uppercase px-2.5 py-0.5 rounded-full border ${
                    STATUS_BADGE[invoice.status]
                  }`}
                >
                  {invoice.status}
                </span>
              </div>
              <div className="text-xs text-neutral-700 space-y-1">
                <div>
                  <span className="font-semibold">Zone:</span>{' '}
                  {invoice.dispatch.deliveryZone || 'Farm Pickup / Direct'}
                </div>
                {invoice.dispatch.vehicleNumber && (
                  <div>
                    <span className="font-semibold">Vehicle No:</span>{' '}
                    {invoice.dispatch.vehicleNumber}
                  </div>
                )}
                {invoice.dispatch.driverContact && (
                  <div>
                    <span className="font-semibold">Driver:</span> {invoice.dispatch.driverContact}
                  </div>
                )}
                <div>
                  <span className="font-semibold">Payment Mode:</span> {invoice.paymentMethod}
                </div>
              </div>
            </div>
          </div>
        </div>

        {/* Line Items Table */}
        <div className="overflow-x-auto rounded-xl border border-emerald-900/15">
          <table className="w-full text-left text-xs sm:text-sm border-collapse">
            <thead>
              <tr className="bg-[#0c3520] text-white text-[11px] uppercase tracking-wider">
                <th className="py-3 px-3 text-center w-10">#</th>
                <th className="py-3 px-3">Item Description</th>
                <th className="py-3 px-3 text-center">HSN</th>
                <th className="py-3 px-3 text-right">Qty</th>
                <th className="py-3 px-3 text-center">Unit</th>
                <th className="py-3 px-3 text-right">Rate</th>
                <th className="py-3 px-3 text-right">Amount</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-neutral-200">
              {invoice.items.length === 0 ? (
                <tr>
                  <td colSpan={7} className="py-6 text-center text-neutral-400 text-xs">
                    No line items added yet.
                  </td>
                </tr>
              ) : (
                invoice.items.map((item, idx) => (
                  <tr key={idx} className={idx % 2 === 0 ? 'bg-white' : 'bg-emerald-50/30'}>
                    <td className="py-2.5 px-3 text-center text-neutral-500">{idx + 1}</td>
                    <td className="py-2.5 px-3">
                      <div className="font-semibold text-neutral-900">{item.name}</div>
                      {item.description && (
                        <div className="text-[11px] text-neutral-500 mt-0.5 whitespace-pre-line">
                          {item.description}
                        </div>
                      )}
                    </td>
                    <td className="py-2.5 px-3 text-center text-neutral-500">{item.hsnCode || '0801'}</td>
                    <td className="py-2.5 px-3 text-right font-medium">{item.quantity}</td>
                    <td className="py-2.5 px-3 text-center text-neutral-600">{item.unit}</td>
                    <td className="py-2.5 px-3 text-right">{fmt(item.rate)}</td>
                    <td className="py-2.5 px-3 text-right font-bold text-neutral-900">
                      {fmt(item.amount)}
                    </td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>

        {/* Totals & Amount in Words */}
        <div className="grid grid-cols-1 sm:grid-cols-12 gap-5 items-start">
          <div className="sm:col-span-7 space-y-3">
            <div className="p-3.5 rounded-xl bg-emerald-50/60 border border-emerald-900/10">
              <div className="text-[10px] font-bold uppercase tracking-wider text-emerald-800">
                Amount in Words
              </div>
              <div className="text-xs font-semibold text-neutral-800 mt-1">
                {numberToIndianWords(invoice.grandTotal)}
              </div>
            </div>

            {invoice.upiId && (
              <div className="p-3.5 rounded-xl bg-amber-50/70 border border-amber-300/60 flex items-center gap-4 text-xs text-neutral-800">
                {invoice.grandTotal > 0 && (
                  <UpiQrCode
                    size={90}
                    upiUri={buildUpiUri({
                      upiId: invoice.upiId,
                      payeeName: 'KSR COCONUTS',
                      amount: invoice.balanceDue > 0 ? invoice.balanceDue : invoice.grandTotal,
                      note: `Invoice ${invoice.invoiceNumber}`,
                    })}
                    className="!p-1 !rounded-xl flex-shrink-0"
                  />
                )}
                <div>
                  <div className="font-bold text-amber-900">Scan &amp; Pay via UPI</div>
                  <div className="font-mono font-semibold mt-0.5">{invoice.upiId}</div>
                  <div className="text-[11px] text-neutral-600 mt-0.5">
                    Amount: ₹{(invoice.balanceDue > 0 ? invoice.balanceDue : invoice.grandTotal).toLocaleString('en-IN')}
                  </div>
                </div>
              </div>
            )}

            {invoice.notes && (
              <div className="text-xs text-neutral-600">
                <span className="font-bold text-neutral-800">Note:</span> {invoice.notes}
              </div>
            )}
          </div>

          <div className="sm:col-span-5 p-4 rounded-xl bg-neutral-50 border border-neutral-200 space-y-2 text-xs">
            <div className="flex justify-between text-neutral-600">
              <span>Subtotal</span>
              <span className="font-semibold text-neutral-900">{fmt(invoice.subtotal)}</span>
            </div>
            {invoice.discountAmount > 0 && (
              <div className="flex justify-between text-emerald-700">
                <span>Discount ({invoice.discountPercent}%)</span>
                <span>-{fmt(invoice.discountAmount)}</span>
              </div>
            )}
            {invoice.deliveryCharge > 0 && (
              <div className="flex justify-between text-neutral-600">
                <span>Delivery / Freight</span>
                <span>{fmt(invoice.deliveryCharge)}</span>
              </div>
            )}
            {invoice.taxAmount > 0 && (
              <div className="flex justify-between text-neutral-600">
                <span>GST ({invoice.taxPercent}%)</span>
                <span>{fmt(invoice.taxAmount)}</span>
              </div>
            )}
            <div className="border-t border-neutral-300 pt-2 flex justify-between text-base font-extrabold text-[#072214]">
              <span>Grand Total</span>
              <span>{fmt(invoice.grandTotal)}</span>
            </div>
            <div className="flex justify-between text-neutral-600 pt-1">
              <span>Amount Paid</span>
              <span className="font-semibold text-emerald-700">{fmt(invoice.amountPaid)}</span>
            </div>
            <div className="flex justify-between font-bold text-amber-800">
              <span>Balance Due</span>
              <span>{fmt(invoice.balanceDue)}</span>
            </div>
          </div>
        </div>

        {/* Footer Terms & Signatory */}
        <div className="pt-4 border-t border-neutral-200 flex flex-col sm:flex-row sm:items-end justify-between gap-4 text-[11px] text-neutral-500">
          <div className="whitespace-pre-line max-w-md">
            <div className="font-bold text-neutral-700 mb-0.5">Terms &amp; Conditions:</div>
            {invoice.terms}
          </div>
          <div className="text-right">
            <div className="h-10" />
            <div className="border-t border-neutral-400 pt-1 px-4 font-bold text-neutral-800">
              For KSR COCONUTS™
            </div>
            <div>Authorized Signatory</div>
          </div>
        </div>
      </div>
    </div>
  );
}
