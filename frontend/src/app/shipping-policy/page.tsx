import type { Metadata } from 'next';
import { LegalPageLayout } from '@/components/LegalPageLayout';

export const metadata: Metadata = {
  title: 'Shipping & Delivery Policy | KSR Coconuts',
  description:
    'Shipping and Delivery Policy for KSR Coconuts retail and wholesale orders from Ethakota, East Godavari.',
  alternates: {
    canonical: '/shipping-policy',
  },
};

export default function ShippingPolicyPage() {
  return (
    <LegalPageLayout
      badge="Delivery Information"
      title="Shipping & Delivery Policy"
      subtitle="Learn how KSR Coconuts harvests, packs, and delivers fresh coconuts and coconut products to your doorstep or business."
      lastUpdated="December 2026"
      sections={[
        {
          title: 'Serviceable Locations',
          content: (
            <ul className="list-disc pl-5 space-y-1.5">
              <li><strong>Local Delivery (East Godavari):</strong> Ethakota, Ravulapalem, Kothapeta, Amalapuram, Rajahmundry, Mandapeta, and nearby towns.</li>
              <li><strong>Regional & Intercity Delivery:</strong> Kakinada, Vijayawada, Visakhapatnam, Guntur, Hyderabad, and major cities across Andhra Pradesh & Telangana.</li>
              <li><strong>Pan-India Wholesale:</strong> Full-load and part-load truck dispatches for bulk buyers across India.</li>
            </ul>
          ),
        },
        {
          title: 'Harvest & Dispatch Timelines',
          content: (
            <p>
              Retail orders confirmed before 11:00 AM IST in local East Godavari zones are typically harvested and delivered the same day. Regional orders are dispatched within 24–48 hours. Wholesale bulk dispatches are scheduled according to the agreed loading date and vehicle availability.
            </p>
          ),
        },
        {
          title: 'Delivery Charges',
          content: (
            <p>
              Delivery charges depend on distance, order weight, and order type (retail vs. wholesale). Any applicable delivery fee is communicated transparently before order confirmation. Free or subsidized delivery may apply on qualifying local orders or promotional offers.
            </p>
          ),
        },
        {
          title: 'Handling of Perishable Goods',
          content: (
            <p>
              Because fresh tender coconuts and natural coconut water are perishable agricultural products, please ensure someone is available at the delivery address to receive the order. If delivery cannot be completed due to an incorrect address or unavailability, re-delivery charges may apply.
            </p>
          ),
        },
        {
          title: 'Order Tracking & Support',
          content: (
            <p>
              For real-time dispatch status or driver coordination, contact us at <a href="tel:+919989152333" className="underline">+91 99891 52333</a> or WhatsApp us with your order reference.
            </p>
          ),
        },
      ]}
    />
  );
}
