# KSR Coconuts — Flutter Mobile App

Android mobile application for **KSR Coconuts™** (`ksrcoconuts.online`), connected to `https://www.ksrcoconuts.online` in release mode.

## Local Development

```powershell
flutter pub get
flutter analyze
flutter run
```

## Release Build (Google Play)

1. Ensure `android/key.properties` is configured from `android/key.properties.example` (never commit `key.properties` or `*.jks`).
2. Build the signed Android App Bundle:
   ```powershell
   flutter build appbundle --release
   ```
   Output: `build/app/outputs/bundle/release/app-release.aab`
