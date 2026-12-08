# POS Resto — Aplikasi Kasir Resto (Flutter)

Aplikasi kasir Android untuk **POS Resto**: meja, tipe order
(dine-in/takeaway/delivery/online), catatan dapur, tiket dapur,
transaksi, cetak struk Bluetooth/PDF, dan
mode offline dengan antrian sinkronisasi. Terhubung ke backend Laravel
lewat **API v1**.

> Backend: `https://github.com/linducip2208/posresto` (`/api/v1`)
> App: `https://github.com/linducip2208/posrestoflutter`
> Prod: `https://posresto.whitelabel.co.id`

## Fitur

- Login kasir (Sanctum token, secure storage) + auto-login + logout
- Seleksi outlet (otomatis bila 1 outlet) — semua transaksi memakai outlet aktif
- Resto: pilih meja (server `/tables` + fallback nomor manual), tipe order,
  catatan dapur per order/item, validasi meja wajib untuk Dine In
- Dapur (KDS): daftar order aktif + status (`new/cooking/ready/served`)
- POS: pencarian menu, scan barcode kamera (debounce, opsional), keranjang,
  diskon/item, modifier (+Keju/dll, dihitung ke unit price)
- Checkout: tunai/split payment, customer, kembalian otomatis
  (cicilan/kasbon legacy disembunyikan dari UI resto; payload tetap
  `is_installment=false` untuk kompatibilitas)
- Anti double-tap: tombol bayar terkunci saat proses + `client_uuid` idempoten
- Offline-first: order antre di SQLite (`pos_offline.db`), terkirim via
  `POST /orders/sync-batch` saat online; badge "menunggu kirim" + retry
- Struk: PDF (58/80mm), share, print Bluetooth thermal + **tiket dapur**
  (`printKitchenTicket`: tanpa harga, font besar, meja + catatan)
- Laporan: penjualan / pembelian / inventori per periode (API nyata)
- Customer: cari, tambah, pilih + poin/loyalty
- Pembelian: supplier (CRUD) + purchase order (buat, ship/receive/cancel)
- Inventori: bahan baku + resep, stock opname (sesi + approval),
  mutasi/audit trail (transfer antar outlet disembunyikan dari nav)
- Penjualan: retur manajerial (approve/reject), tahan transaksi/open-bill
  (hold/resume per meja)
- Loyalitas & promo: reward (redeem + cek saldo), template diskon,
  grup pelanggan
- Sistem: pengguna & peran (CRUD + matriks akses)
- Menu "Lainnya" digating per peran (kasir/gudang/manager/admin/owner,
  waiter/pelayan/dapur/kitchen; fail-open bila peran tak dikenal;
  server tetap menegakkan 403). Cicilan, absensi, dan transfer stok
  disembunyikan dari navigasi (file+test dipertahankan).
- Bahasa Indonesia / English (toggle di Pengaturan, 733 kunci, ada test cakupan)
- Branding: splash gradien biru, login + AppBar biru sesuai paket desain

## Requirements

- Flutter 3.41+ (stable), Dart SDK `^3.11.4`
- Android SDK (minSdk/target lihat `android/app/build.gradle.kts`)
- Backend POS Resto berjalan & reachable (prod: `https://posresto.whitelabel.co.id`)

## Setup

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

Konfigurasi base URL: `lib/config/api_config.dart` (`ApiConfig.baseUrl`) —
satu-satunya sumber URL API. Jangan hard-code URL di file lain.

## Arsitektur singkat

```
lib/
  main.dart                # providers + 401 → login + OutletGate
  config/api_config.dart   # SATU sumber base URL
  models/                  # parsing JSON null-safe (utils/safe_parse.dart)
  providers/               # AuthProvider (user+outlet), CartProvider, OrderProvider
  services/
    api_service.dart       # HTTP + pesan error manusiawi (ID/EN) + hook 401
    auth_service.dart      # login/user/outlets/logout + outlet tersimpan
    secure_token_storage.dart  # token di Keystore/Keychain (bukan prefs)
    offline_sync_service.dart  # SQLite queue + sync-batch idempoten
    printer_service.dart   # struk PDF + Bluetooth
  screens/
    auth/ pos/ orders/ customers/ reports/ settings/ outlet/
    suppliers/ purchases/ inventory/ sales/ loyalty/ system/
  l10n/                    # Indonesia (kunci) + English
  utils/safe_parse.dart + utils/menu_access.dart (gating menu per peran)
```

> Kompatibilitas API aktual terhadap backend `posresto`:
> `docs/POS_RESTO_API_COMPATIBILITY.md`. Endpoint yang belum tersedia
> (`kitchen-status`, `/tables`, `/recipes`, dsb.) menampilkan pesan jujur +
> retry; daftar BLOCKED ada di `docs/POS_RESTO_KNOWN_LIMITATIONS.md`.
> Dokumen `BACKEND_PATCH_*` dan `API_CONTRACT_MOBILE_PARITY` adalah arsip
> historis terhadap backend lama yang berbeda.

## Alur penting

1. Splash → auto-login → `OutletGate`: 1 outlet = otomatis, >1 = pilih,
   0 = hubungi admin. Pilihan tersimpan (`current_outlet_id`).
2. Semua checkout memakai outlet aktif. Server tetap memvalidasi akses outlet,
   harga, stok, diskon, pajak — client tidak dipercaya untuk total.
3. Offline: payload (termasuk `client_uuid`) antre lokal → `sync-batch`
   (maks 50/order batch, idempoten: retry mengembalikan order yang sama).
4. Token 401 (kedaluwarsa/dicabut) → otomatis logout + kembali ke login.

## Release build

```bash
flutter build apk --release
```

Jangan commit keystore. Signing release dikonfigurasi di
`android/app/build.gradle.kts` (baca komentar `signingConfigs` di sana).

## Troubleshooting

| Gejala | Penyebab umum |
|---|---|
| Login gagal padahal kredensial benar | Base URL salah / backend down / user nonaktif |
| "Pilih outlet dulu" | Akun tanpa akses outlet — atur di admin backend |
| Badge "menunggu kirim" tidak hilang | Validasi server gagal — cek `last_error` via log; data tetap aman lokal |
| Printer tidak ketemu | Nyalakan Bluetooth + pairing dulu di sistem Android |
| 422 saat checkout | Produk beda outlet / stok kurang / tipe order tak dikenal |
