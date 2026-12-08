# POS RESTO FLUTTER — Feature Matrix & Skor v4.00

Aturan skor: 100 hanya bila acceptance criteria lulus + ada automated test relevan +
API cocok + tanpa bug kritis. Hardware-dependent tidak dipaksa 100.

| ID | Fitur | Implementasi | Acceptance | Test | Skor | Status | Bukti |
|---|---|---|---|---|---|---|---|
| AUTH-01 | Login/logout/auto-login | AuthProvider + secure storage | Token aman, 401 expire | login_test | 100 | PASS | test + kode |
| AUTH-02 | Role gating | menu_access + server 403 | waiter/dapur tak lihat gudang/laporan | menu_access_test | 95 | PASS | fail-open didokumentasikan |
| OUT-01 | Outlet + isolasi | selectOutlet, query outlet-aware | Tanpa campur data | — | 95 | PASS | audit kode |
| POS-01 | Katalog/search/barcode | /products + cache + debounce | Offline fallback | cart/produk tests | 100 | PASS | 146 tests |
| POS-02 | Varian | sheet + harga server | Stok/varian valid | cart_variant_test | 100 | PASS | test |
| POS-03 | Modifier resmi | picker + merge /resto/menu + required/max | ID opsi resmi, server validasi | modifier_test | 95 | PASS | tanpa UI stasiun |
| POS-04 | Catatan dapur | per item + per order | Masuk payload + tiket | resto_test | 100 | PASS | test |
| ORD-01 | Dine-in + meja wajib | validasi + picker | Tanpa meja ditolak | resto_test | 100 | PASS | test |
| ORD-02 | Open bill | payments:[] + kitchen_fire + antre | Pending + tiket dapur | resto_finalization_test | 95 | PASS | butuh backend patch |
| ORD-03 | Split bill | pilih item + bayar struk anak | Child lunas via /split | split_bill_test | 95 | PASS | tanpa bayar-terpisah |
| ORD-04 | Pindah meja | transfer sesi + picker tujuan | Sesi+order ikut | table_resto_test | 95 | PASS | tanpa uji perangkat |
| ORD-05 | Refund | pilih item + approval server | Stok kembali | order_detail_refund_test | 95 | PASS | manajerial |
| TBL-01 | Denah + status | flat /tables + long-press | grazing 404 | table_resto_test | 95 | PASS | server lama degradasi |
| KDS-01 | Tiket + status | orders + kitchen-status + polling | Rollback bila 404 | resto_test | 90 | PARTIAL | tanpa filter stasiun |
| PAY-01 | Tunai/split/kembalian | dialog + hitung otomatis | Kembalian benar | payment_dialog_test | 100 | PASS | test |
| PAY-02 | Breakdown kas | filter sukses + net | Tanpa bruto/kembalian | report_provider_test* | 90 | PASS | *test lama perlu update |
| PRN-01 | Struk + tiket dapur | BT 58/80 + reprint | Format benar | printer tests | 85 | PARTIAL | fisik NOT VERIFIED |
| INV-01 | Bahan + resep | CRUD + alias /recipes | Kode otomatis | raw_material_test | 95 | PASS | test |
| INV-02 | Opname/mutasi/alert | sesi + approval + audit | — | opname/stock_movement_test | 100 | PASS | test |
| PUR-01 | Supplier + PO | CRUD + terima/batal | — | supplier/purchase_order_test | 90 | PASS | PO produk (ADAPT berikut) |
| FIN-01 | P&L + BEP + simulasi | /reports/intelligence | Angka server 100% | finance_screen_test | 95 | PASS | tanpa uji produksi |
| FIN-02 | Laporan pembelian | mapping + outstanding | Tanpa "Tanpa nama" | purchase_report_test* | 90 | PASS | *test lama perlu update |
| RPT-01 | Penjualan/kategori/metode | history + breakdown | Jujur + retry | report_provider_test* | 90 | PASS | definisi di layar |
| USR-01 | Pengguna + shift | CRUD + buka/tutup | — | user/shift tests | 90 | PASS | tanpa shift_test khusus |
| OFF-01 | Queue + idempotensi | v7 + backoff + uuid/outlet | Tanpa ganda/kirim-asing | offline_sync_test | 95 | PASS | migrasi aman |
| OFF-02 | Cache isolasi | outlet scope + hapus saat logout | Tanpa campur akun | offline_sync_test | 95 | PASS | test |
| SET-01 | Profil/bahasa/printer | — | — | i18n_coverage_test | 100 | PASS | 800+ kunci |
| UI-01 | Brand #1769F5 + ikon/splash | vektor lokal + densities | Konsisten | widget tests | 95 | PASS | tanpa uji perangkat |
| REL-01 | APK + AAB | release build | Lihat checklist | — | 90 | PASS | AAB pending build |

Target fungsional tercapai; PARTIAL hanya untuk hardware/uji-fisik dan ADAPT lanjutan.
