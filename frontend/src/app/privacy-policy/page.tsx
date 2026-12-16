import type { Metadata } from 'next';
import { LegalPageLayout } from '@/components/LegalPageLayout';

export const metadata: Metadata = {
  title: 'Privacy Policy | KSR Coconuts',
  description:
    'Privacy Policy for KSR Coconuts website (ksrcoconuts.online) and mobile application. Learn how we collect, use, store, and protect customer data.',
  alternates: {
    canonical: '/privacy-policy',
  },
};

export default function PrivacyPolicyPage() {
  return (
    <LegalPageLayout
      badge="Legal & Play Store Compliance"
      title="Privacy Policy"
      subtitle="KSR Coconuts respects your privacy and is committed to protecting the personal data you share through our website (ksrcoconuts.online) and mobile application."
      lastUpdated="December 2026"
      sections={[
        {
          title: 'Information We Collect',
          content: (
            <>
              <p>
                When you browse our website, use the KSR Coconuts mobile app, create an account, or place a retail or wholesale order, we may collect:
              </p>
              <ul className="list-disc pl-5 space-y-1.5">
                <li><strong>Contact & Account Details:</strong> Full name, mobile phone number, email address, and delivery address.</li>
                <li><strong>Order & Transaction Data:</strong> Products ordered, quantities, delivery preferences, and UPI/payment reference IDs (we do not store sensitive card PINs or UPI passwords).</li>
                <li><strong>Technical & Device Information:</strong> Basic device type, OS version, app version, and crash diagnostics to improve app stability and security.</li>
              </ul>
            </>
          ),
        },
        {
          title: 'How We Use Your Information',
          content: (
            <ul className="list-disc pl-5 space-y-1.5">
              <li>To process, pack, and deliver your coconut and farm-product orders accurately.</li>
              <li>To send order confirmations, dispatch updates, and customer support responses via phone, SMS, WhatsApp, or email.</li>
              <li>To verify payments, issue invoices, and handle cancellations, returns, or refunds.</li>
              <li>To improve our website, mobile app performance, and regional delivery coverage.</li>
            </ul>
          ),
        },
        {
          title: 'Data Sharing & Third Parties',
          content: (
            <p>
              We do <strong>not</strong> sell, rent, or trade your personal information to third-party marketers. Information is shared only when strictly necessary with trusted logistics/delivery partners to fulfill your order, payment processors (such as UPI/banking gateways) to verify transactions, or legal authorities when required by Indian law.
            </p>
          ),
        },
        {
          title: 'Data Security & Retention',
          content: (
            <p>
              We use HTTPS encryption and access-controlled storage to safeguard your personal data. Account and order records are retained only as long as needed to provide services, resolve disputes, and comply with statutory tax and accounting obligations.
            </p>
          ),
        },
        {
          title: 'Your Rights & Account Deletion',
          content: (
            <p>
              You may request access to, correction of, or deletion of your personal account and associated data at any time. To request account deletion, please visit our{' '}
              <a href="/delete-account" className="font-bold text-[#1B5E20] dark:text-primary-light underline">
                Account Deletion Page
              </a>{' '}
              or email us at <a href="mailto:ksrcoconuts@gmail.com" className="underline">ksrcoconuts@gmail.com</a>.
            </p>
          ),
        },
        {
          title: 'Children’s Privacy',
          content: (
            <p>
              Our website and mobile app are intended for general audiences and business buyers aged 18 and above (or under parental supervision). We do not knowingly collect personal data from children under 13.
            </p>
          ),
        },
        {
          title: 'Grievance Officer & Contact',
          content: (
            <p>
              For any privacy questions or data requests, contact <strong>KSR Coconuts</strong>, Ethakota, East Godavari, Andhra Pradesh – 533238, India. Phone: <a href="tel:+919989152333" className="underline">+91 99891 52333</a> | Email: <a href="mailto:ksrcoconuts@gmail.com" className="underline">ksrcoconuts@gmail.com</a>.
            </p>
          ),
        },
      ]}
    />
  );
}
