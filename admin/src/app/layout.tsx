import type { Metadata } from "next";
import { Nunito } from "next/font/google";
import "./globals.css";

const nunito = Nunito({
  variable: "--font-nunito",
  subsets: ["latin"],
  weight: ["400", "600", "700", "800", "900"],
  display: "swap",
});

export const metadata: Metadata = {
  title: "KSR Coconuts | Admin Dashboard",
  description: "Management console for KSR Coconuts products, orders, invoices, UPI payments, and site content.",
  robots: {
    index: false,
    follow: false,
  },
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="en" className={`${nunito.variable} h-full antialiased dark`}>
      <body className="min-h-full flex flex-col font-sans bg-[#07110b] text-neutral-100">
        {children}
      </body>
    </html>
  );
}
