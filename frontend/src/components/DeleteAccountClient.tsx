'use client';

import React, { useState } from 'react';
import { LegalPageLayout } from '@/components/LegalPageLayout';
import { Trash2, CheckCircle2, AlertTriangle } from 'lucide-react';

export const DeleteAccountClient: React.FC = () => {
  const [formData, setFormData] = useState({
    name: '',
    phone: '',
    email: '',
    reason: 'No longer using the app',
    confirmed: false,
  });
  const [status, setStatus] = useState<'idle' | 'submitting' | 'submitted'>('idle');

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!formData.confirmed) return;
    setStatus('submitting');

    try {
      await fetch('/api/public/inquiries', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          section: 'account_deletion',
          customerName: formData.name,
          phone: formData.phone,
          email: formData.email,
          message: `[Account Deletion Request] Reason: ${formData.reason}`,
        }),
      });
    } catch {
      // Best-effort non-blocking API log
    }

    setStatus('submitted');
    setFormData({
      name: '',
      phone: '',
      email: '',
      reason: 'No longer using the app',
      confirmed: false,
    });
  };

  const deletionFormCard = (
    <div className="bg-card-bg border border-card-border rounded-2xl p-6 sm:p-8 shadow-sm">
      <div className="flex items-center gap-3 mb-4">
        <div className="w-10 h-10 rounded-xl bg-red-50 dark:bg-red-950/40 text-red-600 dark:text-red-400 flex items-center justify-center border border-red-200 dark:border-red-900">
          <Trash2 className="w-5 h-5" />
        </div>
        <div>
          <h2 className="text-xl font-bold text-text-base">
            Request Account & Data Deletion
          </h2>
          <p className="text-xs sm:text-sm text-neutral-600 dark:text-neutral-400">
            Submit your registered phone number or email to permanently delete your KSR Coconuts account.
          </p>
        </div>
      </div>

      {status === 'submitted' ? (
        <div className="p-5 rounded-xl bg-emerald-50 dark:bg-emerald-950/40 border border-emerald-200 dark:border-emerald-800 text-emerald-800 dark:text-emerald-200 flex items-start gap-3 text-sm font-semibold">
          <CheckCircle2 className="w-5 h-5 text-emerald-600 flex-shrink-0 mt-0.5" />
          <div>
            <p>
              Your account deletion request has been submitted to KSR Coconuts.
            </p>
            <p className="font-normal mt-1 text-xs sm:text-sm">
              Our team will verify your registered details and complete permanent deletion within 7–14 business days. You will receive a confirmation via email or SMS/WhatsApp.
            </p>
          </div>
        </div>
      ) : (
        <form onSubmit={handleSubmit} className="space-y-4 mt-4">
          <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
            <div>
              <label className="block text-xs font-bold uppercase tracking-wider text-neutral-600 dark:text-neutral-400 mb-1.5">
                Full Name
              </label>
              <input
                type="text"
                required
                placeholder="Your registered name"
                value={formData.name}
                onChange={(e) => setFormData({ ...formData, name: e.target.value })}
                className="w-full bg-bg-base border border-card-border rounded-xl px-4 py-3 text-sm text-text-base focus:outline-none focus:border-[#1B5E20]"
              />
            </div>
            <div>
              <label className="block text-xs font-bold uppercase tracking-wider text-neutral-600 dark:text-neutral-400 mb-1.5">
                Registered Phone Number
              </label>
              <input
                type="tel"
                required
                placeholder="+91 98765 43210"
                value={formData.phone}
                onChange={(e) => setFormData({ ...formData, phone: e.target.value })}
                className="w-full bg-bg-base border border-card-border rounded-xl px-4 py-3 text-sm text-text-base focus:outline-none focus:border-[#1B5E20]"
              />
            </div>
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
            <div>
              <label className="block text-xs font-bold uppercase tracking-wider text-neutral-600 dark:text-neutral-400 mb-1.5">
                Registered Email Address
              </label>
              <input
                type="email"
                required
                placeholder="you@example.com"
                value={formData.email}
                onChange={(e) => setFormData({ ...formData, email: e.target.value })}
                className="w-full bg-bg-base border border-card-border rounded-xl px-4 py-3 text-sm text-text-base focus:outline-none focus:border-[#1B5E20]"
              />
            </div>
            <div>
              <label className="block text-xs font-bold uppercase tracking-wider text-neutral-600 dark:text-neutral-400 mb-1.5">
                Reason for Deletion (Optional)
              </label>
              <select
                value={formData.reason}
                onChange={(e) => setFormData({ ...formData, reason: e.target.value })}
                className="w-full bg-bg-base border border-card-border rounded-xl px-4 py-3 text-sm text-text-base focus:outline-none focus:border-[#1B5E20]"
              >
                <option value="No longer using the app">No longer using the app</option>
                <option value="Privacy concerns">Privacy concerns</option>
                <option value="Switching to another account">Switching to another account</option>
                <option value="Other">Other</option>
              </select>
            </div>
          </div>

          <label className="flex items-start gap-3 p-3.5 rounded-xl bg-cream border border-[#C89B3C]/30 cursor-pointer text-xs sm:text-sm text-neutral-700 dark:text-neutral-300">
            <input
              type="checkbox"
              required
              checked={formData.confirmed}
              onChange={(e) => setFormData({ ...formData, confirmed: e.target.checked })}
              className="mt-1 accent-[#1B5E20]"
            />
            <span>
              I understand that deleting my KSR Coconuts account is permanent and cannot be undone. Any active pending orders should be completed or cancelled before deletion.
            </span>
          </label>

          <button
            type="submit"
            disabled={status === 'submitting'}
            className="inline-flex items-center justify-center gap-2 px-7 py-3.5 rounded-full bg-red-600 hover:bg-red-700 text-white font-bold text-sm shadow-sm transition-colors disabled:opacity-50 cursor-pointer"
          >
            <Trash2 className="w-4 h-4" />
            <span>{status === 'submitting' ? 'Submitting Request...' : 'Submit Deletion Request'}</span>
          </button>
        </form>
      )}
    </div>
  );

  return (
    <LegalPageLayout
      badge="Google Play Data Safety"
      title="Account Deletion"
      subtitle="Request permanent deletion of your KSR Coconuts mobile app account and associated personal data."
      lastUpdated="December 2026"
      extraContent={deletionFormCard}
      sections={[
        {
          title: 'How to Delete Your Account',
          content: (
            <ul className="list-disc pl-5 space-y-1.5">
              <li><strong>Web Request Form:</strong> Complete and submit the deletion request form above on <span className="font-semibold">ksrcoconuts.online/delete-account</span>.</li>
              <li><strong>Email Request:</strong> Send an email to <a href="mailto:ksrcoconuts@gmail.com" className="underline">ksrcoconuts@gmail.com</a> from your registered email with the subject <em>&ldquo;Account Deletion Request&rdquo;</em> and your registered phone number.</li>
              <li><strong>Phone / WhatsApp:</strong> Contact our support team at <a href="tel:+919989152333" className="underline">+91 99891 52333</a> for verification and assistance.</li>
            </ul>
          ),
        },
        {
          title: 'Data That Is Permanently Deleted',
          content: (
            <ul className="list-disc pl-5 space-y-1.5">
              <li>Your account profile (name, phone number, email address, and login credentials).</li>
              <li>Saved delivery addresses and app notification preferences.</li>
              <li>Cart items, wishlist, and non-transactional app activity logs.</li>
            </ul>
          ),
        },
        {
          title: 'Data Retained for Legal Compliance',
          content: (
            <div className="flex items-start gap-3">
              <AlertTriangle className="w-5 h-5 text-[#C89B3C] flex-shrink-0 mt-0.5" />
              <p>
                Certain completed transaction records, tax invoices, and payment references may be retained in anonymized or restricted archival form solely as required by Indian tax, GST, and accounting regulations, or to resolve pending disputes/refunds, after which they are permanently purged.
              </p>
            </div>
          ),
        },
        {
          title: 'Processing Timeline',
          content: (
            <p>
              Verified account deletion requests are processed within <strong>7–14 business days</strong>. Once completed, your account cannot be recovered and you will need to register again to place future orders through the app.
            </p>
          ),
        },
      ]}
    />
  );
};
