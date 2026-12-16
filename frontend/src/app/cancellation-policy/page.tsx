import type { Metadata } from 'next';
import { LegalPageLayout } from '@/components/LegalPageLayout';

export const metadata: Metadata = {
  title: 'Cancellation Policy | KSR Coconuts',
  description:
    'Order Cancellation Policy for KSR Coconuts retail and bulk wholesale orders.',
  alternates: {
    canonical: '/cancellation-policy',
  },
};

export default function CancellationPolicyPage() {
  return (
    <LegalPageLayout
      badge="Order Policy"
      title="Cancellation Policy"
      subtitle="Clear guidelines on when and how you can cancel your retail or wholesale order with KSR Coconuts."
      lastUpdated="December 2026"
      sections={[
        {
          title: 'Retail Order Cancellations',
          content: (
            <p>
              Retail orders can be cancelled free of charge <strong>before the order is harvested or dispatched</strong> (typically within 1 hour of placing the order, or before 9:00 AM IST for scheduled morning deliveries). Once fresh coconuts are cut and out for delivery, cancellation is not available.
            </p>
          ),
        },
        {
          title: 'Bulk & Wholesale Order Cancellations',
          content: (
            <p>
              Wholesale and bulk orders require dedicated farm harvesting, grading, and transport booking. Cancellations for bulk orders must be requested at least <strong>24 hours prior to the scheduled loading time</strong>. If harvesting or vehicle loading has already commenced, actual labor or transport booking costs may be deducted.
            </p>
          ),
        },
        {
          title: 'How to Request a Cancellation',
          content: (
            <p>
              To cancel an order quickly, call or WhatsApp our support team at{' '}
              <a href="tel:+919989152333" className="font-bold underline">+91 99891 52333</a>{' '}
              or email <a href="mailto:ksrcoconuts@gmail.com" className="underline">ksrcoconuts@gmail.com</a> with your order ID and registered phone number.
            </p>
          ),
        },
        {
          title: 'Cancellations by KSR Coconuts',
          content: (
            <p>
              In rare cases where severe weather, unserviceable delivery locations, or stock unavailability prevents fulfillment, KSR Coconuts reserves the right to cancel an order and issue a 100% refund of any prepaid amount.
            </p>
          ),
        },
      ]}
    />
  );
}
