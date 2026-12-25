# KSR Coconuts — Backend API

Standalone Next.js 16 API server backed by MongoDB & Mongoose for the Customer Frontend, Admin Dashboard, and Flutter Mobile App.

## API Endpoints

### Public
- `GET /api/public/site-data` — Site settings, products, delivery zones, gallery, reviews, FAQs, active festival banners, active coupons, and live notifications
- `GET /api/public/version` — Live sync version counter
- `POST /api/public/inquiries` — Submit customer/wholesale enquiry
- `POST /api/public/payments` — Submit UPI payment order & UTR
- `POST /api/public/customer-login` — Record customer login/session & broadcast login alert
- `POST /api/public/orders` — Submit app order
- `POST /api/public/fcm-token` — Register device FCM push token

### Cron & Auto-Alerts
- `GET|POST /api/cron/notifications` — Dispatches due scheduled notifications and IST daily-timed Message Library alerts (configured in `vercel.json` + 60s Node background ticker)

### Admin (JWT Cookie Protected)
- `POST /api/admin/auth/login`
- `POST /api/admin/auth/logout`
- `GET /api/admin/auth/me`
- `/api/admin/products` (includes Back-in-Stock Auto-Alert on restock), `/api/admin/delivery`, `/api/admin/gallery`, `/api/admin/festivals`
- `/api/admin/faqs`, `/api/admin/reviews`, `/api/admin/inquiries`, `/api/admin/invoices`, `/api/admin/payments`, `/api/admin/coupons`
- `/api/admin/notifications`, `/api/admin/messages`, `/api/admin/settings`, `POST /api/admin/seed`

## Environment Variables

Copy `.env.example` to `.env.local` and configure `MONGODB_URI`, `ADMIN_EMAIL`, `ADMIN_PASSWORD` (or `ADMIN_PASSWORD_HASH`), `JWT_SECRET`, and optionally `CRON_SECRET`.

## Commands

```bash
npm install
npm run dev      # http://localhost:4000
npm run build
npm run start
```
