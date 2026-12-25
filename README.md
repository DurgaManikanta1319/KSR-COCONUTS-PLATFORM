# 🌴 KSR Coconuts™

<p align="center">

![Next.js](https://img.shields.io/badge/Next.js-16-black?style=for-the-badge&logo=nextdotjs)
![React](https://img.shields.io/badge/React-19-61DAFB?style=for-the-badge&logo=react)
![TypeScript](https://img.shields.io/badge/TypeScript-5-blue?style=for-the-badge&logo=typescript)
![TailwindCSS](https://img.shields.io/badge/TailwindCSS-v4-38BDF8?style=for-the-badge&logo=tailwindcss)
![MongoDB](https://img.shields.io/badge/MongoDB-Mongoose_9-47A248?style=for-the-badge&logo=mongodb)
![Flutter](https://img.shields.io/badge/Flutter-Android_%26_iOS-02569B?style=for-the-badge&logo=flutter)
![WhatsApp](https://img.shields.io/badge/WhatsApp-Integrated-25D366?style=for-the-badge&logo=whatsapp)

</p>

Official monorepo for **KSR Coconuts™** — showcasing and delivering farm-fresh tender coconuts, mature coconuts, copra, coconut water, cold-pressed coconut oil, and B2B wholesale supply directly from **Ethakota, East Godavari, Andhra Pradesh, India**.

---

## 🏗 System Architecture

The repository is organized into four independently deployable applications backed by a single MongoDB database:

```mermaid
flowchart LR
    Visitor["Customer Browser"] --> Frontend["frontend/ (Next.js :3000)"]
    AdminUser["Admin Browser"] --> Admin["admin/ (Next.js :3001)"]
    MobileUser["Android / iOS App"] --> Mobile["mobile/flutter_app/ (Flutter)"]

    Frontend -->|"/api/* rewrite"| Backend["backend/ (Next.js API :4000)"]
    Admin -->|"/api/* rewrite + JWT Cookie"| Backend
    Mobile -->|"HTTPS REST API"| Backend

    Backend --> DB[("MongoDB Atlas")]
```

- **Frontend (`frontend/`)** and **Admin (`admin/`)** proxy `/api/*` requests to `backend/` via `next.config.ts` rewrites (`NEXT_PUBLIC_API_URL`), keeping admin JWT cookies same-origin and avoiding CORS issues.
- **Mobile (`mobile/flutter_app/`)** connects directly to `https://www.ksrcoconuts.online` in release mode (`http://localhost:3000` or user-configured URL in debug mode) with automatic offline seed fallback.

---

## 📁 Folder Structure

```text
KSR-Coconuts-Official/
├── frontend/                  # Customer-facing Next.js 16 storefront (port 3000)
│   ├── public/                # Brand logos, product, banner & gallery images
│   ├── scripts/               # dev-with-services.mjs (starts backend/admin with frontend)
│   ├── src/
│   │   ├── app/               # App Router pages (/about, /contact, legal policies, SEO)
│   │   ├── components/        # Hero, Products, Wholesale, Delivery, UPI modal, Footer, etc.
│   │   ├── context/           # AppContext (theme, language, live site data)
│   │   ├── i18n/              # English & Telugu translations
│   │   ├── lib/               # Default fallback seed data
│   │   └── utils/             # WhatsApp message builder & confetti utilities
│   ├── .env.example
│   ├── next.config.ts
│   ├── package.json
│   └── README.md
│
├── admin/                     # Standalone Next.js 16 Admin Dashboard (port 3001)
│   ├── public/                # Admin brand logo
│   ├── src/
│   │   ├── app/               # /admin/* routes (orders, customers, inventory, pricing, reports, etc.)
│   │   ├── components/        # AdminShell, InvoicePreview, UpiQrCode
│   │   ├── lib/               # JWT session verification (auth.ts) & API client
│   │   ├── types/             # Invoice TypeScript definitions
│   │   └── proxy.ts           # Route protection middleware
│   ├── .env.example
│   ├── next.config.ts
│   ├── package.json
│   └── README.md
│
├── backend/                   # Standalone Next.js 16 API server + Mongoose (port 4000)
│   ├── src/
│   │   ├── app/api/           # /api/public/* and /api/admin/* route handlers
│   │   ├── i18n/              # Bilingual seed translations
│   │   ├── lib/               # mongodb.ts, auth.ts, rate-limit.ts, site-sync.ts, crud-handlers.ts
│   │   ├── models/            # 20 Mongoose schemas (Product, Order, Customer, Invoice, etc.)
│   │   └── proxy.ts           # API route auth guard
│   ├── .env.example
│   ├── next.config.ts
│   ├── package.json
│   └── README.md
│
├── mobile/
│   └── flutter_app/           # Flutter mobile application (ksrcoconuts.online)
│       ├── android/           # Gradle, AndroidManifest, release signing config
│       ├── ios/               # iOS Runner project
│       ├── lib/               # Screens, models, services, theme, state, widgets
│       ├── assets/            # App icons, splash, audio, product & gallery images
│       ├── test/              # Widget tests
│       ├── pubspec.yaml
│       ├── analysis_options.yaml
│       └── README.md
│
├── docs/
│   ├── architecture/          # System architecture notes
│   ├── deployment/            # Vercel, backend & Google Play Store guides
│   └── screenshots/           # Store & privacy policy screenshots
│
├── .gitignore
├── AGENTS.md
├── CLAUDE.md
├── README.md
└── start-all.ps1              # Windows PowerShell launcher for Backend, Admin & Frontend
```

---

## ✨ Key Features by Application

- **Customer Frontend (`frontend/`)**:
  - Bilingual UI (**English** & **Telugu**) with light/dark mode
  - Product catalog with live pricing, stock status, and UPI QR checkout modal
  - B2B wholesale & customer enquiry forms with smart WhatsApp integration
  - Delivery zone rate calculator (Ethakota, Ravulapalem, Amalapuram, Kakinada, Rajahmundry)
  - Dedicated `/about`, `/contact`, and Play Store legal pages (`/privacy-policy`, `/terms`, `/refund-policy`, `/return-policy`, `/cancellation-policy`, `/shipping-policy`, `/delete-account`)
  - Admin-controlled announcement modal, festival banners, and maintenance mode
  - SEO JSON-LD structured data, `robots.txt`, and `sitemap.xml`
- **Admin Dashboard (`admin/`)**:
  - JWT cookie-authenticated management console (`/admin/login`)
  - Order management, customer directory, inventory movements, and price history
  - Product, pricing, delivery zone (min order, ₹/piece charge, order requirement & `Show in App` toggle), gallery, review, FAQ, and festival banner CRUD
  - Direct device photo upload (saved to MongoDB) for Products, Orchard Gallery, Team Members, and Home Hero Image
  - Marketing coupons, 15-category Message Library & Auto-Alerts (daily IST greetings, critical admin alerts, customer reminders), Android Notification Shade Preview, and manual/cron push triggers
  - Tax Invoice / Retail Bill / Wholesale Estimate / Delivery Challan generator with print preview
  - UPI payment order tracking & UTR verification, enquiry management, and maintenance controls
- **Backend API (`backend/`)**:
  - REST endpoints under `/api/public/*`, `/api/admin/*`, and `/api/cron/notifications` (Vercel Cron + 60s Node background ticker)
  - Back-in-Stock Auto-Alerts on product restock and Auto-Login Broadcasts via Firebase Cloud Messaging (FCM)
  - MongoDB Atlas connection caching with DNS SRV fallback and database seeding (`/api/admin/seed`)
- **Flutter Mobile App (`mobile/flutter_app/`)**:
  - Native Android/iOS shopping (`ksrcoconuts.online`, v`1.0.4+5`), Harvest Bag with live MongoDB coupons & zone-based minimum piece enforcement, Morning Subscriptions, Bulk Wholesale calculator, and UPI checkout with UTR + WhatsApp screenshot verification
  - Integrated in-app Admin Command Center with biometric/fingerprint lock, live MongoDB sync, and instant AAB Update Popup + App Info & Release History page
  - KSR Dark Emerald notification redesign with Read All, Delete All, and swipe-to-delete animations; My Orders & Receipts with Coconut/UPI share cards and delete support
  - Strict SIM OTP auth, 48-hour session auto-logout, PurlyEdit Studio & QA Core Team showcase, and back-navigation history with double-back exit guard
  - Offline-resilient with local seed data and `shared_preferences`

---

## 🛠 Technologies Used

| Layer | Stack |
|---|---|
| Customer Frontend | Next.js 16, React 19, TypeScript 5, Tailwind CSS v4, Framer Motion, Lucide React, tsParticles, QRCode |
| Admin Dashboard | Next.js 16, React 19, TypeScript 5, Tailwind CSS v4, Jose (JWT), Lucide React, QRCode |
| Backend API | Next.js 16 App Router API Routes, MongoDB, Mongoose 9, Jose (JWT), bcryptjs |
| Mobile App | Flutter (Dart SDK `^3.13.5`), `http`, `url_launcher`, `qr_flutter`, `google_fonts`, `shared_preferences`, `audioplayers`, `video_player`, `flutter_local_notifications`, `firebase_core`, `firebase_messaging`, `image_picker` |

---

## 🔐 Environment Configuration

Never commit `.env` or `.env.local` files. Create local environment files from each `.env.example`:

1. **`backend/.env.local`** (from `backend/.env.example`):
   ```env
   MONGODB_URI=mongodb+srv://<username>:<password>@<cluster>.mongodb.net/ksr_coconuts?retryWrites=true&w=majority
   ADMIN_EMAIL=admin@ksrcoconuts.com
   ADMIN_PASSWORD=change-this-strong-password
   JWT_SECRET=replace-with-a-64-char-random-secret-key
   ```

2. **`admin/.env.local`** (from `admin/.env.example`):
   ```env
   NEXT_PUBLIC_API_URL=http://localhost:4000
   NEXT_PUBLIC_FRONTEND_URL=http://localhost:3000
   JWT_SECRET=replace-with-a-64-char-random-secret-key   # Must match backend
   ```

3. **`frontend/.env.local`** (from `frontend/.env.example`):
   ```env
   NEXT_PUBLIC_API_URL=http://localhost:4000
   ```

---

## 🚀 Installation & Development Commands

**Quick Start (Windows PowerShell — starts Backend, Admin, and Frontend together):**
```powershell
.\start-all.ps1
```

Or run each service in its own terminal:

### 1. Backend API (Port 4000)
```bash
cd backend
npm install
npm run dev
```

### 2. Customer Frontend (Port 3000)
```bash
cd frontend
npm install
npm run dev        # Starts backend/admin alongside frontend (use `npm run dev:only` for frontend alone)
```

### 3. Admin Dashboard (Port 3001)
```bash
cd admin
npm install
npm run dev
```

### 4. Flutter Mobile App
```bash
cd mobile/flutter_app
flutter pub get
flutter analyze
flutter run
```

---

## 📦 Production Builds

```bash
# Backend
cd backend && npm run build && npm run start

# Frontend
cd frontend && npm run build && npm run start

# Admin
cd admin && npm run build && npm run start
```

---

## 🌐 Deployment Information

- **Frontend (`frontend/`)**: Live at **`https://www.ksrcoconuts.online`** (`ksr-coconuts-frontend.vercel.app`) — Vercel Root Directory `frontend`, with `NEXT_PUBLIC_API_URL` and `NEXT_PUBLIC_ADMIN_URL`.
- **Admin (`admin/`)**: Live at **`https://ksr-coconuts-admin.vercel.app`** (also proxied at `https://www.ksrcoconuts.online/admin`) — Vercel Root Directory `admin`, with `NEXT_PUBLIC_API_URL`, `NEXT_PUBLIC_FRONTEND_URL`, and `JWT_SECRET` (matching `backend`).
- **Backend (`backend/`)**: Live at **`https://ksr-coconuts-backend.vercel.app`** — Vercel Root Directory `backend`, with `MONGODB_URI`, `ADMIN_EMAIL`, `ADMIN_PASSWORD`, and `JWT_SECRET`.

See [docs/deployment/DEPLOYMENT_GUIDE.md](docs/deployment/DEPLOYMENT_GUIDE.md) for full details.

---

## 📱 Flutter Android Build Instructions

1. Ensure `mobile/flutter_app/android/local.properties` points to your local Android SDK and Flutter SDK.
2. Create `mobile/flutter_app/android/key.properties` from `mobile/flutter_app/android/key.properties.example` with your upload keystore credentials (never commit `key.properties` or `*.jks`).
3. Verify dependencies and static analysis:
   ```bash
   cd mobile/flutter_app
   flutter pub get
   flutter analyze
   ```
4. Build a signed Android App Bundle (`.aab`) for Google Play when ready:
   ```bash
   flutter build appbundle --release
   ```

---

## ✅ Google Play Store Preparation Checklist

- [x] Application ID verified (`ksrcoconuts.online` in `mobile/flutter_app/android/app/build.gradle.kts`)
- [x] Release upload keystore (`key.jks`) generated and backed up securely outside Git
- [x] `mobile/flutter_app/android/key.properties` configured locally (gitignored)
- [x] `version` in `mobile/flutter_app/pubspec.yaml` set (`1.0.0+1`)
- [x] App icon & adaptive icon verified (`assets/images/app_icon.png`)
- [x] Store listing icon, feature graphic & phone screenshots uploaded to Play Console
- [x] Privacy Policy URL (`https://www.ksrcoconuts.online/privacy-policy`) & in-app legal policies verified
- [x] Release `ApiService.baseUrl` points to production (`https://www.ksrcoconuts.online`)
- [x] `flutter analyze` passes with zero errors and signed `app-release.aab` submitted to Play Console Closed Testing

---

## 📍 Location & Contact

- **Farm & Dispatch**: Ethakota, East Godavari, Andhra Pradesh 533238, India
- **Website**: `https://www.ksrcoconuts.online`

© 2026 KSR Coconuts™. All Rights Reserved.
