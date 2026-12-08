# POS RESTO — Feature Inventory & Decisions (FINALIZATION v3.00)

## KEEP (resto inti)
Meja, Dapur KDS, Menu, Stok Alert, Sinkronisasi, Shift Kasir, Laporan Penjualan/Inventori, Pengguna & Peran, Printer Kasir+Dapur, Outlet, Bahasa, Profil, Pengaturan, Pelanggan (minimal), Poin & Reward, Template Diskon, Grup Pelanggan (ganti Reseller→VIP saat ADAPT), Mutasi Stok, Bahan Baku & Resep, Supplier, Purchase Order, Stock Opname, Retur (manajerial, rencana rename Void/Refund), Tahan Transaksi/Open-bill (1 entri, seksi Resto).

## HIDE FROM NAVIGATION (diterapkan v3.00, file+test dipertahankan)
| Modul | Tindakan |
|---|---|
| Cicilan & Uang Muka (`installment_screen.dart`) | Entri nav dihapus; file+test dipertahankan |
| Absensi (`attendance_screen.dart`) | Entri nav dihapus (Shift Kasir adalah sumber operasional) |
| Transfer Stok (`transfer_list_screen.dart`) | Entri nav dihapus (hanya relevan multi-outlet) |
| Duplikat Tahan Transaksi (seksi Penjualan) | Dihapus; pertahankan entri seksi Resto "Open bill per meja" |
| Toggle Cicilan/Kasbon di POS | Chip + input periode dihapus; payload `is_installment=false` |
| Panel Deposit (Topup/Pakai/Refund) | Disembunyikan untuk waiter/kasir/dapur; tampil untuk owner/admin/manager |

## ADAPT FOR RESTAURANT (berikutnya, bukan v3.00)
Retur → "Void/Refund resto"; PO produk → PO bahan baku; Opname produk → opname bahan baku; `Reseller` → `VIP/Korporat`; copy kasbon/deposit → bahasa open-bill.

## STATUS v3.01 — patch backend menutup sebagian besar BLOCKED
Backend `posresto` dipatch (lihat `docs/BACKEND_MOBILE_COMPAT.md` di repo backend):
open-bill + alias resto, `kitchen-status`, `/tables`, `/recipes`,
`/attendances/history`, `/reports/purchases`, `order_types` resto default,
raw-material `code`/`unit_id` opsional. Daftar di bawah adalah kondisi SEBELUM
patch (server lama); Flutter + backend patch kini selaras.
1. `POST /orders` + `payments:[]` + `kitchen_fire:true` → 422 (`payments min:1`, field tak dikenal).
2. `items[].modifiers` format Flutter → 422 (`modifier_option_id` wajib). Mitigasi v3.00: kirim alias `modifier_option_id` (=`modifier_id`).
3. `POST /orders/{id}/kitchen-status` → 404.
4. `GET /tables`, `POST /tables/{id}/status` → 404 (ada `/resto/tables` beda kontrak).
5. `GET /recipes?product_id=`, `POST /recipes` → 404 (ada `/resto/recipes*` beda kontrak).
6. `GET /attendances/history` → 404. `GET /reports/purchases` → 404 (fallback client-side).
7. Field resto (`table_id/table_number/note(s)/waiter_name/kitchen_note`) lolos validasi tapi diabaikan server.
8. `POST /raw-materials` tanpa `code`/`unit_id` → 422 (wajib isi di UI).

Detail audit: subagent retail-legacy + backend-compat (arsip sesi). Rekomendasi patch backend: izinkan `kitchen_fire` + `payments:[]`, teruskan field resto, longgarkan modifiers, alias `/tables` + `/kitchen-status` + `/recipes`, validasi `held-carts items.*.quantity` + alias `qty`.
