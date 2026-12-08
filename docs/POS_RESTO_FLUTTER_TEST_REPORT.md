# POS RESTO FLUTTER — Test Report v4.00

## Flutter (`flutter test`)
- Hasil: **146/146 lulus** (0 gagal), ±20 dtk.
- Cakupan: 40 file test — login, outlet, peran, POS cart/varian, modifier resmi,
  resto domain (order type/meja/note), KDS label, tabel + transfer sesi,
  split-bill, refund, payment, offline sync + isolasi user/outlet, shift-less,
  supplier/PO/opname/transfer/mutasi/attendance/raw-material/resep,
  purchase report (kontrak aktual), finance/BEP screen, i18n (800+ kunci),
  menu access, formatters, widget utama.
- `flutter analyze`: **bersih** (No issues found).

## Backend (`php artisan test`)
- Hasil: **539+/539 lulus** (ApiTest 52/52 termasuk transfer sesi + session_id).
- Cakupan: order open-bill, alias resto, sync-batch, kitchen-status, tables flat
  + status + transfer, recipe alias, raw-material auto-code, held-cart qty,
  purchases, attendance history, master data, checkout, KDS, split.

## Yang TIDAK diuji otomatis (eksplisit)
- Perangkat Android fisik (instal, login, order dine-in→KDS→bayar, cetak).
- Backend produksi `posresto.whitelabel.co.id` (uji integrasi live).
- Printer Bluetooth fisik (cetak struk + tiket dapur).
- Video promo diputar di luar APK (file tervalidasi header MP4).

## Regression policy
Setiap bug → tambah test kontrak sebelum klaim selesai. Tidak ada test yang
dihapus/di-mock untuk menghijaukan hasil.
