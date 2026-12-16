# Deployment Guide

## 1. Backend (`backend/`)
- **Root Directory**: `backend`
- **Build Command**: `npm run build` (`next build --webpack`)
- **Required Environment Variables**:
  - `MONGODB_URI`
  - `ADMIN_EMAIL`
  - `ADMIN_PASSWORD` or `ADMIN_PASSWORD_HASH`
  - `JWT_SECRET`

## 2. Customer Frontend (`frontend/`)
- **Root Directory**: `frontend`
- **Build Command**: `npm run build`
- **Required Environment Variables**:
  - `NEXT_PUBLIC_API_URL` (URL of deployed `backend`)

## 3. Admin Dashboard (`admin/`)
- **Root Directory**: `admin`
- **Build Command**: `npm run build`
- **Required Environment Variables**:
  - `NEXT_PUBLIC_API_URL` (URL of deployed `backend`)
  - `NEXT_PUBLIC_FRONTEND_URL` (URL of deployed `frontend`)
  - `JWT_SECRET` (exact same value as `backend`)

## 4. Flutter Android (`mobile/flutter_app/`)
- Configure `android/key.properties` from `android/key.properties.example`.
- Run `flutter pub get && flutter analyze`.
- Build release bundle: `flutter build appbundle --release`.
