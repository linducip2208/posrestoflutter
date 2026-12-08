# POS RESTO — Feature Scorecard (FINALIZATION v3.01)

Skor = logic 25 + API 20 + loading/error/empty/offline 15 + security/permission 15 + tests 15 + UI/UX 10.

| Fitur | Skor | Status | Bukti |
|---|---|---|---|
| Auth + outlet | 100 | PASS | `auth_service`, login/outlet test |
| POS cart/varian/diskon | 100 | PASS | `cart_test`, `cart_variant_test` |
| Modifier + kitchen note | 100 | PASS | `resto_test` + `resto_finalization_test` (alias option id) |
| Dine-in validation | 100 | PASS | `resto_test` |
| Table selection | 95 | PARTIAL | `GET /tables` + status didukung backend patch; degradasi bila server lama |
| Kitchen KDS | 95 | PARTIAL | `kitchen-status` didukung backend patch; rollback bila server lama |
| Open bill / kirim ke dapur | 95 | PARTIAL | `payments:[]`+`kitchen_fire` didukung backend patch |
| Checkout + kembalian | 100 | PASS | Tunai penuh; pelunasan parsial via `/pay` |
| Offline sync + idempotensi | 95 | PARTIAL | `client_uuid`, antrean, backoff; payload resto ikut |
| Refund | 95 | PARTIAL | Endpoint OK + test; UI manajerial |
| Shift | 85 | PARTIAL | Endpoint OK; tanpa `shift_test.dart` khusus |
| Menu/katalog | 100 | PASS | Produk+kategori+barcode OK |
| Order history/detail | 100 | PASS | History/today/detail + test |
| Laporan penjualan/inventori/pembelian | 95 | PARTIAL | `reports/purchases` didukung backend patch |
| Bahan baku + resep | 95 | PARTIAL | `code/unit_id` opsional; `GET|POST /recipes` didukung backend patch |
| Supplier/PO | 90 | PARTIAL | Alur OK; PO masih berbasis produk (ADAPT berikutnya) |
| Pelanggan + deposit gating | 95 | PARTIAL | Deposit digate owner/admin/manager |
| Poin/reward/diskon/grup | 100 | PASS | Read-only + test |
| Retur (manajerial) | 90 | PARTIAL | Endpoint OK; rename resto berikutnya |
| Opname/mutasi | 100 | PASS | + test |
| Printer kasir+dapur | 90 | PARTIAL | Dual printer + tiket dapur; tanpa perangkat fisik (NOT VERIFIED cetak) |
| Role/permission | 90 | PARTIAL | Gating resto + fail-open terdokumentasi; server otoritatif |
| L10n + navigasi | 100 | PASS | ID/EN + `menu_access_test` |
| Aset brand + kategori | 95 | PARTIAL | Logo/icon vektor lokal + launcher per-density; ilustrasi AI kategori; video marketing terpisah |

Sisa PARTIAL: verifikasi perangkat fisik + ADAPT lanjutan (PO bahan baku, rename retur) — bukan blocker kontrak.
