# POS RESTO — Feature Scorecard (FINALIZATION v3.00)

Skor = logic 25 + API 20 + loading/error/empty/offline 15 + security/permission 15 + tests 15 + UI/UX 10.

| Fitur | Skor | Status | Bukti |
|---|---|---|---|
| Auth + outlet | 100 | PASS | `auth_service`, login/outlet test |
| POS cart/varian/diskon | 100 | PASS | `cart_test`, `cart_variant_test` |
| Modifier + kitchen note | 100 | PASS | `resto_test` + `resto_finalization_test` (alias option id) |
| Dine-in validation | 100 | PASS | `resto_test` |
| Table selection | 80 | PARTIAL | UI+parse OK; `GET /tables` BLOCKED → degradasi manual |
| Kitchen KDS | 80 | PARTIAL | UI + optimistic OK; `kitchen-status` BLOCKED → rollback |
| Open bill / kirim ke dapur | 80 | PARTIAL | Alur + offline OK; `payments:[]` ditolak backend (422) |
| Checkout + kembalian | 95 | PARTIAL | Tunai penuh OK; split/partial resto belum |
| Offline sync + idempotensi | 95 | PARTIAL | `client_uuid`, antrean, backoff; payload resto ikut; sync-batch ikut batasan `POST /orders` |
| Refund | 95 | PARTIAL | Endpoint OK + test; UI manajerial |
| Shift | 85 | PARTIAL | Endpoint OK; tanpa `shift_test.dart` khusus |
| Menu/katalog | 100 | PASS | Produk+kategori+barcode OK |
| Order history/detail | 100 | PASS | History/today/detail + test |
| Laporan penjualan/inventori | 90 | PARTIAL | `reports/purchases` fallback client-side |
| Bahan baku | 90 | PARTIAL | CRUD OK; `code/unit_id` wajib; resep BLOCKED |
| Supplier/PO | 90 | PARTIAL | Alur OK; PO masih berbasis produk (ADAPT berikutnya) |
| Pelanggan + deposit gating | 95 | PARTIAL | Deposit digate owner/admin/manager |
| Poin/reward/diskon/grup | 100 | PASS | Read-only + test |
| Retur (manajerial) | 90 | PARTIAL | Endpoint OK; rename resto berikutnya |
| Opname/mutasi | 100 | PASS | + test |
| Printer kasir+dapur | 90 | PARTIAL | Dual printer + tiket dapur; tanpa perangkat fisik (NOT VERIFIED cetak) |
| Role/permission | 90 | PARTIAL | Gating resto + fail-open terdokumentasi; server otoritatif |
| L10n + navigasi | 100 | PASS | ID/EN + `menu_access_test` |

Belum 100 terutama karena BLOCKED BY BACKEND (meja, dapur, open-bill, resep, purchase-report) — bukan karena UI.
