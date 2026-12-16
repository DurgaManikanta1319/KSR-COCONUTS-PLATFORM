# KSR Coconuts — Admin Dashboard

Standalone Next.js 16 management console for **KSR Coconuts™**.

## Features

- JWT-authenticated admin login (`/admin/login`)
- Product & price management (`/admin/products`)
- Delivery zone management (`/admin/delivery`)
- Gallery & festival banner management (`/admin/gallery`, `/admin/festivals`)
- Invoice & billing generator (`/admin/invoices`)
- UPI payment verification (`/admin/payments`)
- Customer enquiries & maintenance mode (`/admin/inquiries`, `/admin/maintenance`, `/admin/content`)

## Environment Variables

Copy `.env.example` to `.env.local`:

```env
NEXT_PUBLIC_API_URL=http://localhost:4000
NEXT_PUBLIC_FRONTEND_URL=http://localhost:3000
JWT_SECRET=replace-with-a-64-char-random-secret-key
```

`JWT_SECRET` must match `backend/.env.local`.

## Commands

```bash
npm install
npm run dev      # http://localhost:3001
npm run build
npm run start
npm run lint
```
