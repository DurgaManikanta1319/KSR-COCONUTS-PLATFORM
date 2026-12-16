import type { Metadata } from 'next';
import { DeleteAccountClient } from '@/components/DeleteAccountClient';

export const metadata: Metadata = {
  title: 'Account Deletion | KSR Coconuts',
  description:
    'Request permanent deletion of your KSR Coconuts mobile app account and associated personal data.',
  alternates: {
    canonical: '/delete-account',
  },
};

export default function DeleteAccountPage() {
  return <DeleteAccountClient />;
}
