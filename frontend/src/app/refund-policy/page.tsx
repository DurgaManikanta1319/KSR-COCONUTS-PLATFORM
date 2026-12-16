import type { Metadata } from 'next';
import { LegalPageLayout } from '@/components/LegalPageLayout';

export const metadata: Metadata = {
  title: 'Refund Policy | KSR Coconuts',
  description:
    'Refund Policy for KSR Coconuts orders, UPI payments, cancellations, and quality claims.',
  alternates: {
    canonical: '/refund-policy',
  },
};

export default function RefundPolicyPage() {
  return (
    <LegalPageLayout
      badge="Payment & Refunds"
      title="Refund Policy"
      subtitle="Transparent refund timelines and eligibility criteria for prepaid orders, cancellations, and approved quality claims."
      lastUpdated="December 2026"
      sections={[
        {
          title: 'Refund Eligibility',
          content: (
            <ul className="list-disc pl-5 space-y-1.5">
              <li>Orders cancelled within the eligible window under our Cancellation Policy.</li>
              <li>Prepaid orders that could not be fulfilled or delivered by KSR Coconuts.</li>
              <li>Approved quality or quantity discrepancy claims verified under our Return Policy.</li>
              <li>Duplicate UPI or bank payments made in error for the same order.</li>
            </ul>
          ),
        },
        {
          title: 'Refund Processing Timeline',
          content: (
            <p>
              Once a refund is approved, it is initiated within <strong>24–48 hours</strong> and credited to your original payment method (UPI, bank account, or wallet) within <strong>5–7 business days</strong>, depending on your bank’s processing schedule.
            </p>
          ),
        },
        {
          title: 'Partial Refunds',
          content: (
            <p>
              If only part of a batch is damaged or missing upon delivery, KSR Coconuts will issue a proportional refund or an instant replacement for the affected items, based on your preference.
            </p>
          ),
        },
        {
          title: 'Refund Support',
          content: (
            <p>
              If you have not received an approved refund after 7 business days, please share your order ID and UPI transaction reference with us at{' '}
              <a href="mailto:ksrcoconuts@gmail.com" className="underline">ksrcoconuts@gmail.com</a> or{' '}
              <a href="tel:+919989152333" className="underline">+91 99891 52333</a>.
            </p>
          ),
        },
      ]}
    />
  );
}
