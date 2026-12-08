# POS RESTO — Product Requirements (FINALIZATION v3.00)

Sumber kebenaran: implementasi Flutter `lib/` + backend `posresto` (`routes/api.php`).

## 1. Identitas
- Nama: POS Resto. Base URL produksi: `https://posresto.whitelabel.co.id/api/v1`
  (`lib/config/api_config.dart`, single source, override via `--dart-define=API_BASE_URL=`).
- Bahasa: Indonesia default, English via `LangProvider`.

## 2. Cakupan resto (wajib)
1. Dashboard: omzet/transaksi/avg/belum-lunas dari `GET /orders/today` + stok menipis dari `GET /inventory/forecast`. Tanpa angka palsu.
2. POS: kategori, search, gambar (`Fmt.productImageUrl` → `<origin>/storage/...`), varian, modifier (+harga), note per item, qty, diskon item, keranjang, tipe order (dine_in/takeaway/delivery/online), validasi dine-in wajib meja, pembayaran, kembalian, struk, tiket dapur, kirim-ke-dapur (open bill).
3. Meja: list + status (available/occupied/reserved/dirty), pilih meja, refresh. `GET /tables` dan `POST /tables/{id}/status` **BLOCKED BY BACKEND (404)** → degradasi: input meja manual + tandai occupied best-effort.
4. KDS: antrean + tombol Mulai Masak/Siap Saji/Disajikan. `POST /orders/{id}/kitchen-status` **BLOCKED (404)** → optimistic + rollback, dokumentasikan.
5. Waiter: meja + pesan + status pesanan. Gating via `restoServiceRoles`/`kitchenRoles`.
6. Menu: katalog `GET /products`, `GET /categories`, `POST /products/barcode`. Tanpa CRUD (kelola web-admin).
7. Order: aktif/riwayat/detail/status/pembayaran/cetak ulang/tiket dapur/refund (`POST /orders/{id}/refund` OK)/pembatalan sesuai backend/search/filter.
8. Payment: tunai/QRIS/transfer/kartu sesuai `GET /payment-methods`. Cicilan/kasbon **disembunyikan dari UI resto** (payload `is_installment=false` tetap dikirim untuk kompatibilitas).
9. Shift: buka/tutup/modal/kas masuk-keluar/refund/selisih/cetak (`POST /shifts/open|close` OK).
10. Inventory resto: bahan baku (`GET|POST /raw-materials`, `PUT /raw-materials/{id}`), resep **BLOCKED** (`GET|POST /recipes` 404 vs `/resto/recipes*` beda kontrak), stok, supplier/PO dipertahankan untuk bahan baku (PO produk → migrasi ke bahan baku, belum wajib).
11. Reporting: penjualan harian/bulanan/kategori/menu/terlaris/metode/dine-in-vs-takeaway + HPP/margin/pengeluaran/laba bila backend sediakan; stok/pemakaian/waste; shift. `GET /reports/purchases` **BLOCKED (404)** → fallback agregasi client-side dari `GET /purchase-orders`.

## 3. Bukan resto (disembunyikan, file+test dipertahankan)
Cicilan & Uang Muka, Absensi, Transfer Stok antar outlet, duplikat Tahan Transaksi seksi Penjualan, toggle Cicilan/Kasbon di POS, panel Deposit untuk peran waiter/kasir/dapur.

## 4. Acceptance
Semua angka dari API/perhitungan lokal valid; tidak ada dead button di jalur resto utama; error/loading/empty/offline ditangani; 401/403/422/429/500 diparse via `ApiException`.
