import type { Metadata } from 'next';
import { LegalPageLayout } from '@/components/LegalPageLayout';

export const metadata: Metadata = {
  title: 'Terms & Conditions | KSR Coconuts',
  description:
    'Terms and Conditions governing the use of KSR Coconuts website (ksrcoconuts.online) and mobile application.',
  alternates: {
    canonical: '/terms',
  },
};

export default function TermsPage() {
  return (
    <LegalPageLayout
      badge="Legal Agreement"
      title="Terms & Conditions"
      subtitle="By accessing ksrcoconuts.online or using the KSR Coconuts mobile application, you agree to the following terms and conditions."
      lastUpdated="December 2026"
      sections={[
        {
          title: 'Acceptance of Terms',
          content: (
            <p>
              These Terms & Conditions govern your use of the KSR Coconuts website, mobile application, and ordering services operated by KSR Coconuts, Ethakota, East Godavari, Andhra Pradesh. If you do not agree with these terms, please refrain from using our services.
            </p>
          ),
        },
        {
          title: 'Account Registration & Accuracy',
          content: (
            <p>
              When creating an account or placing an order, you agree to provide accurate, current, and complete contact and delivery information. You are responsible for maintaining the confidentiality of your account credentials and all activities under your account.
            </p>
          ),
        },
        {
          title: 'Products, Pricing & Availability',
          content: (
            <p>
              Coconuts and agricultural products are natural commodities subject to seasonal harvest conditions. Prices displayed on our website and app are in Indian Rupees (INR) and may be updated based on daily farm-gate market rates. Bulk/wholesale orders are confirmed based on stock availability and agreed transport terms.
            </p>
          ),
        },
        {
          title: 'Orders & Payments',
          content: (
            <p>
              Orders placed via our website, mobile app, or official WhatsApp channel are subject to verification and acceptance. Payments can be made via supported UPI methods, bank transfer, or approved cash-on-delivery options where available.
            </p>
          ),
        },
        {
          title: 'Acceptable Use',
          content: (
            <p>
              You agree not to misuse our platform, attempt unauthorized access to our systems, submit false inquiries or fraudulent orders, or copy/redistribute KSR Coconuts branding, photography, or content without prior written permission.
            </p>
          ),
        },
        {
          title: 'Limitation of Liability',
          content: (
            <p>
              KSR Coconuts strives to deliver fresh, high-quality produce on schedule. However, we are not liable for indirect or consequential delays caused by force majeure events, extreme weather, road closures, or third-party transport disruptions. Our maximum liability for any order is limited to the value of the affected order.
            </p>
          ),
        },
        {
          title: 'Governing Law & Jurisdiction',
          content: (
            <p>
              These terms are governed by the laws of India. Any disputes arising from the use of our services shall be subject to the exclusive jurisdiction of the courts in East Godavari District, Andhra Pradesh.
            </p>
          ),
        },
      ]}
    />
  );
}
