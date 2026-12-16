# KSR Coconuts — Customer Frontend

Next.js 16 customer-facing website for **KSR Coconuts™** (Ethakota, East Godavari, Andhra Pradesh).

## Features

- Bilingual support (English & Telugu)
- Product catalog with live pricing and UPI QR checkout
- Wholesale enquiry and contact forms
- Delivery zone rate calculator
- Festival & announcement banners (managed via Admin Dashboard)
- SEO metadata, `robots.txt`, and `sitemap.xml`

## Environment Variables

Copy `.env.example` to `.env.local`:

```env
NEXT_PUBLIC_API_URL=http://localhost:4000
```

All `/api/*` requests are proxied to `NEXT_PUBLIC_API_URL` via `next.config.ts` rewrites.

## Commands

```bash
npm install
npm run dev      # http://localhost:3000
npm run build
npm run start
npm run lint
```
