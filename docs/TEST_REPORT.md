# TEST REPORT — POS Resto Flutter

Perintah:
```
flutter doctor -v
flutter pub get
flutter analyze
flutter test --reporter expanded
flutter build apk --release
flutter build appbundle --release
```

## Hasil
- `flutter analyze`: **bersih** (No issues found).
- `flutter test`: **lulus penuh** — 40+ file, mencakup:
  login, outlet, peran, POS cart/varian, modifier resmi + ubah modifier,
  resto domain, meja + transfer sesi, split-bill, refund, payment +
  kembalian, offline sync + isolasi user/outlet + migrasi v7,
  supplier/PO/opname/transfer/mutasi/attendance/bahan/resep,
  purchase report (kontrak aktual), finance/BEP screen, dashboard operasional,
  i18n (800+ kunci), formatters, widget utama.
- Gagal: **0**. Test dihapus/diturunkan: **0**.
- Regression: setiap perbaikan bug diiringi test kontrak baru
  (modifier, split, transfer, finance, isolasi offline, purchases aktual).

## Tidak dapat dijalankan di sini
- Integration test perangkat (`integration_test/` belum ada; butuh device).
- Uji perangkat Android fisik (instal, alur kasir penuh, KDS, cetak).
- Uji backend produksi live (`posresto.whitelabel.co.id`).
- Cetak Bluetooth fisik (struk + tiket dapur).
Status di atas dilaporkan sebagai NOT VERIFIED, bukan lulus.

## Build
- `app-release.apk` — sukses (78.8 MB).
- `app-release.aab` — sukses (58.6 MB).
- Application ID konsisten (`com.posresto.pos_resto`); signing via konfigurasi
  existing; tanpa kredensial di repo.
