import type { Metadata } from 'next';
import { ContactPageClient } from '@/components/ContactPageClient';

export const metadata: Metadata = {
  title: 'Contact Us | KSR Coconuts — Customer Support & Inquiries',
  description:
    'Contact KSR Coconuts in Ethakota, East Godavari. Call +91 99891 52333, chat on WhatsApp, email ksrcoconuts@gmail.com, or submit an online support inquiry.',
  alternates: {
    canonical: '/contact',
  },
};

export default function ContactPage() {
  return <ContactPageClient />;
}
