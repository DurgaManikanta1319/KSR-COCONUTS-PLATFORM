# KSR Coconuts — Backend API

Standalone Next.js 16 API server backed by MongoDB & Mongoose for the Customer Frontend, Admin Dashboard, and Flutter Mobile App.

## API Endpoints

### Public
- `GET /api/public/site-data` — Site settings, products, delivery zones, gallery, reviews, FAQs, and active festival banners
- `POST /api/public/inquiries` — Submit customer/wholesale enquiry
- `POST /api/public/payments` — Submit UPI payment order & UTR

### Admin (JWT Cookie Protected)
- `POST /api/admin/auth/login`
- `POST /api/admin/auth/logout`
- `GET /api/admin/auth/me`
- `/api/admin/products`, `/api/admin/delivery`, `/api/admin/gallery`, `/api/admin/festivals`
- `/api/admin/faqs`, `/api/admin/reviews`, `/api/admin/inquiries`, `/api/admin/invoices`, `/api/admin/payments`
- `/api/admin/settings`, `POST /api/admin/seed`

## Environment Variables

Copy `.env.example` to `.env.local` and configure `MONGODB_URI`, `ADMIN_EMAIL`, `ADMIN_PASSWORD` (or `ADMIN_PASSWORD_HASH`), and `JWT_SECRET`.

## Commands

```bash
npm install
npm run dev      # http://localhost:4000
npm run build
npm run start
```
