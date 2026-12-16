# System Architecture — KSR Coconuts™

## Overview

KSR Coconuts™ is split into four independent applications:

1. **`frontend/`** — Public Next.js 16 storefront (`ksr-coconuts-frontend`, default port `3000`).
2. **`admin/`** — Protected Next.js 16 admin panel (`ksr-coconuts-admin`, default port `3001`).
3. **`backend/`** — Next.js 16 API server (`ksr-coconuts-backend`, default port `4000`) connected to MongoDB via Mongoose.
4. **`mobile/flutter_app/`** — Cross-platform Flutter application (`com.ksrcoconuts.app`).

## Request Flow

- Browser requests to `frontend` (`/api/public/*`) and `admin` (`/api/admin/*`) are proxied to `backend` using Next.js `rewrites()` configured via `NEXT_PUBLIC_API_URL`.
- Admin authentication uses an `HttpOnly` JWT cookie (`ksr_admin_session`) signed with `JWT_SECRET` by `backend/src/app/api/admin/auth/login/route.ts` and verified in both `admin/src/proxy.ts` / `admin/src/lib/auth.ts` and `backend/src/lib/admin-api.ts`.
- Mobile requests hit `backend` directly over HTTP/HTTPS via `ApiService`.
