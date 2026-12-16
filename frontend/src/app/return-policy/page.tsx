import type { Metadata } from 'next';
import { LegalPageLayout } from '@/components/LegalPageLayout';

export const metadata: Metadata = {
  title: 'Return Policy | KSR Coconuts',
  description:
    'Return and Replacement Policy for fresh coconuts, coconut water, copra, and cold-pressed coconut oil from KSR Coconuts.',
  alternates: {
    canonical: '/return-policy',
  },
};

export default function ReturnPolicyPage() {
  return (
    <LegalPageLayout
      badge="Quality Guarantee"
      title="Return Policy"
      subtitle="Our policy for returns and replacements on perishable fresh coconuts and packaged coconut products."
      lastUpdated="December 2026"
      sections={[
        {
          title: 'Perishable Fresh Produce Policy',
          content: (
            <p>
              Fresh tender coconuts, mature coconuts, and unpasteurized coconut water are natural perishable items. Therefore, physical returns are not accepted after delivery unless the items delivered are damaged, spoiled, or incorrect.
            </p>
          ),
        },
        {
          title: 'Reporting Damaged or Spoiled Items',
          content: (
            <p>
              If you receive damaged, cracked, spoiled, or incorrect products, please report the issue within <strong>24 hours of delivery</strong> (or at the time of delivery for local/wholesale orders) by sending clear photos or a short video via WhatsApp to{' '}
              <a href="tel:+919989152333" className="font-bold underline">+91 99891 52333</a> or email to{' '}
              <a href="mailto:ksrcoconuts@gmail.com" className="underline">ksrcoconuts@gmail.com</a>.
            </p>
          ),
        },
        {
          title: 'Non-Perishable & Packaged Products',
          content: (
            <p>
              Sealed bottles of cold-pressed coconut oil, dry coconut, and copra may be returned or replaced within <strong>48 hours of delivery</strong> if the seal is intact and the product is defective or incorrect.
            </p>
          ),
        },
        {
          title: 'Resolution: Replacement or Refund',
          content: (
            <p>
              Upon verification, we will arrange a free replacement in the next available delivery slot or process a full/partial refund in accordance with our{' '}
              <a href="/refund-policy" className="font-bold text-[#1B5E20] dark:text-primary-light underline">
                Refund Policy
              </a>.
            </p>
          ),
        },
      ]}
    />
  );
}
