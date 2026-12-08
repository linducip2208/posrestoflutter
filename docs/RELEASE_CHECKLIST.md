# RELEASE CHECKLIST — POS Resto Flutter (FINAL, tanpa push)

## Konfigurasi
- [x] Nama POS Resto di seluruh UI (login, about, splash, manifest label)
- [x] Application ID `com.posresto.pos_resto` (tidak diganti)
- [x] Version `1.0.0+1` (naikkan saat rilis Play)
- [x] API produksi `https://posresto.whitelabel.co.id/api/v1`
- [x] Tanpa banner debug, endpoint dev, kredensial, dummy data

## Aset & UI
- [x] Launcher icon + foreground per-density brand #1769F5
- [x] Splash + warna sistem #1769F5
- [x] Logo + placeholder kategori lokal terkompresi (AI ilustrasi, bukan foto produk)
- [x] Video promo di `marketing/` (tidak dibundel APK)
- [x] i18n ID/EN 800+ kunci, lulus coverage test

## Keamanan rilis
- [x] Tanpa secret/key/password di repo; keystore tidak di-commit
- [x] Signing via konfigurasi existing (`key.properties` template)
- [x] Permission minimal; HTTPS produksi

## Build (terverifikasi, exit sukses)
- [x] `flutter analyze` bersih
- [x] `flutter test` lulus penuh
- [x] `flutter build apk --release` → `build/app/outputs/flutter-apk/app-release.apk` (78.8 MB)
- [x] `flutter build appbundle --release` → `build/app/outputs/bundle/release/app-release.aab` (58.6 MB)
- [x] Instalasi/smoke: BUTUH perangkat (NOT VERIFIED)

## Sebelum distribusi (manusia)
- [ ] Naikkan versionCode/versionName
- [ ] Uji perangkat + backend produksi + printer fisik
- [ ] Review listing Play (screenshot resto asli)
- [ ] Upload AAB — HANYA dengan persetujuan eksplisit
