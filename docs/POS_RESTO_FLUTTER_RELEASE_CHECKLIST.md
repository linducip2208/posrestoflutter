# POS RESTO FLUTTER — Release Checklist v4.00

## Identitas & konfigurasi
- [x] Nama aplikasi POS Resto (logo "POSRetail" dihapus di semua aset)
- [x] Application ID konsisten (`com.posresto.pos_resto` — tidak diganti)
- [x] Version `1.0.0+1` (naikkan saat rilis Play)
- [x] API produksi `https://posresto.whitelabel.co.id/api/v1`, tanpa endpoint debug
- [x] Tanpa banner debug, tanpa kredensial/test data di repo

## Aset & UI
- [x] Launcher icon + foreground per-density dari brand #1769F5
- [x] Splash + warna sistem #1769F5
- [x] Logo + placeholder kategori lokal & terkompresi
- [x] Video promo di `marketing/` (tidak dibundel APK)

## Keamanan rilis
- [x] Tanpa secret/key/password di repo; keystore tidak di-commit
- [x] Signing release via `key.properties` (template saja di repo)
- [x] Permission minimal (internet, kamera opsional, BT; tanpa lokasi di >30)
- [x] HTTPS produksi; cleartext hanya dev

## Build
- [x] `flutter analyze` bersih
- [x] `flutter test` 146/146
- [x] `flutter build apk --release` — `app-release.apk` (78.8 MB)
- [x] `flutter build appbundle --release` — `app-release.aab` (58.6 MB)
- [ ] Simpan mapping/symbol bila perlu diagnosis crash

## Sebelum upload Play Console (butuh manusia)
- [ ] Uji perangkat fisik + backend produksi
- [ ] Uji printer Bluetooth fisik
- [ ] Naikkan versionName/versionCode
- [ ] Review listing Play (ikon, screenshot resto asli)

JANGAN upload AAB ke Play tanpa persetujuan eksplisit.
