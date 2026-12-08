# FINAL AUDIT — POS Resto Flutter

Tanggal: 2026-12-08. Branch `main`, tree bersih, tanpa push (menunggu persetujuan).
Baseline awal: analyze bersih, 146 test lulus, APK 78.8 MB + AAB 58.6 MB terverifikasi.

## 1. Arsitektur aktual
- `lib/main.dart`: providers (Auth, Cart, Order, Table, Product, Report, Lang),
  `OutletGate`, 401 → `expireSession`, bottom-nav shell.
- `lib/config/api_config.dart`: satu sumber base URL
  (`https://posresto.whitelabel.co.id/api/v1`, override `--dart-define=API_BASE_URL=`).
- `lib/services/api_service.dart`: HTTP + `ApiException` (401/403/422/429/500),
  token dari secure storage, debounce 401.
- `lib/services/offline_sync_service.dart`: SQLite `pos_offline.db` **v7**
  (products, product_variants, payment_methods, offline_orders + kolom
  user_id/outlet_id + indeks), batch 50, backoff, idempotensi client_uuid.
- `lib/providers/*`: Auth (session + outlet), Cart (resto state), Order
  (CRUD + kitchen-status + split), Table (flat + status + transfer),
  Product (katalog + cache), Report (history + breakdown).
- Printer: `printer_service.dart` dual target (kasir BT + dapur BT, fallback).

## 2. Masalah ditemukan & perbaikan (audit → implementasi)
| # | Masalah | Perbaikan | Bukti |
|---|---|---|---|
| 1 | Logo/teks "Retail" tampil di login | `POS Resto` | login_screen.dart |
| 2 | Label retail statis (Gudang, Reseller) | `Gudang Bahan`, `VIP` + EN | strings_en + test |
| 3 | Modifier tanpa UI (tak terkirim) | Picker resmi + merge `/resto/menu` + validasi required/max | modifier_test (4+) |
| 4 | Keranjang tak bisa ubah modifier | `setItemModifiers` + tombol ubah | modifier_test |
| 5 | `order_channel` selalu default server | Kirim `order_channel` = tipe order | cart payload test |
| 6 | KDS tanpa refresh otomatis | Timer 30 dtk + jeda background + observer dispose | kode + review |
| 7 | Judul KDS & menu resto tak terlokalisasi | `S.t` + kunci EN | i18n test |
| 8 | DB query antrean tanpa scope pemilik | Kolom user/outlet + filter + hapus cache saat logout | offline_sync_test (isolasi) |
| 9 | Fingerprint UUID tanpa outlet | Sertakan `outlet_id` | pos_screen |
| 10 | Payment cache global | Scope per outlet | offline_sync_test |
| 11 | Purchases pecah (`total_cost`/`name`/`trend`) | Mapping kontrak aktual + outstanding by_status | purchase_report_test |
| 12 | Breakdown kas hitung bruto | Filter sukses + kurangi kembalian (`netAmount`) | report_provider |
| 13 | Order tak parse service/tip/delivery/deposit | Field ditambah | model test |
| 14 | Tanpa layar finansial/BEP | `FinanceScreen` dari `/reports/intelligence` | finance_screen_test |
| 15 | Tanpa split bill UI | Sheet + bayar struk anak via `/split` | split_bill_test |
| 16 | Tanpa pindah meja UI | Transfer sesi + `session_id` di `/tables` | table_resto_test |
| 17 | Dashboard tanpa operasional | Kartu tipe/meja/dapur/shift/terlaris | home_operational_test |
| 18 | Tiket dapur tanpa modifier | Snapshot kasir → tiket + struk | kode (server tak ekspos) |
| 19 | Gambar katalog decode penuh | `cacheWidth: 400` | product_card |
| 20 | Tipe pickup tak ada | `RestoOrderType.pickup` (backend-valid) | model |

## 3. Re-audit (akhir)
- `flutter analyze`: bersih. `flutter test`: lulus penuh (regression §9).
- Tidak ada TODO/FIXME, secret, atau endpoint fiktif di `lib/`.
- Dead code: tidak ditemukan pola duplikat besar; modul retail hidden tetap
  diuji (tidak dihapus agar riwayat + dependensi aman).

## 4. Sisa jujur (bukan FINAL palsu)
- Perangkat fisik, backend produksi, printer fisik: NOT VERIFIED.
- Gabung meja: backend tanpa endpoint → BLOCKED (terdokumentasi).
- Filter stasiun KDS di UI: backend tersedia, UI pakai `/orders` → ditunda jujur.
- Menu AI bukan foto produk; video promo di luar APK.
