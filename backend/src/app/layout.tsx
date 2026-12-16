import type { Metadata } from "next";

export const metadata: Metadata = {
  title: "KSR Coconuts API Server",
  description: "Backend API service for KSR Coconuts storefront, admin dashboard, and mobile app.",
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="en">
      <body>{children}</body>
    </html>
  );
}
