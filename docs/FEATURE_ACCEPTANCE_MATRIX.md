# FEATURE ACCEPTANCE MATRIX — POS Resto Flutter

Skor = correctness 25 + API 20 + loading/error/offline 15 + security/permission 15
+ automated test 15 + UI/UX 10. 100 hanya bila semua kriteria lulus + bukti.

| ID | Fitur | Acceptance criteria | Test | Skor | Status | Bukti |
|---|---|---|---|---|---|---|
| AUTH-01 | Login/logout/auto-login | Token aman, 401 expire, tanpa bocor log | login_test | 100 | PASS | test hijau |
| AUTH-02 | Role gating | waiter/dapur tak lihat gudang/laporan; server 403 final | menu_access_test | 95 | PASS | fail-open didokumentasikan |
| OUT-01 | Outlet + isolasi | Query/cache per outlet; ganti outlet aman | offline_sync_test | 95 | PASS | scope v7 |
| POS-01 | Katalog/search/barcode/filter | Offline fallback, stok tersedia/habis | cart/produk tests | 100 | PASS | test hijau |
| POS-02 | Varian | Harga/stok varian, validasi server | cart_variant_test | 100 | PASS | test hijau |
| POS-03 | Modifier resmi | Picker, wajib/opsional, min/max, harga benar, ID resmi | modifier_test | 95 | PASS | tanpa UI stasiun |
| POS-04 | Ubah modifier di keranjang | In-place, posisi baris tetap | modifier_test | 100 | PASS | test hijau |
| POS-05 | Catatan dapur per item | Masuk payload + tiket | resto_test | 100 | PASS | test hijau |
| ORD-01 | Dine-in + meja wajib | Tanpa meja ditolak; pickup/takeaway bebas | resto_test | 100 | PASS | test hijau |
| ORD-02 | Open bill + kirim dapur | payments:[] + kitchen_fire; antre offline | resto_finalization_test | 95 | PASS | butuh backend patch |
| ORD-03 | Split bill + bayar | Struk anak lunas via /split | split_bill_test | 95 | PASS | tanpa bayar-terpisah |
| ORD-04 | Pindah meja | Transfer sesi ikut order | table_resto_test | 95 | PASS | tanpa uji perangkat |
| ORD-05 | Gabung meja | — | — | — | BLOCKED | backend tanpa endpoint |
| ORD-06 | Refund manajerial | Approval server, stok kembali | order_detail_refund_test | 95 | PASS | manajerial |
| TBL-01 | Denah + status + manual | Grazing 404, status dirty/cleaning | table_resto_test | 95 | PASS | degradasi jujur |
| KDS-01 | Tiket + status + auto-refresh | 30 dtk, jeda background, rollback 404 | resto/table tests | 90 | PASS | polling jujur, tanpa stasiun |
| PAY-01 | Tunai/split/kembalian/parsial | Hitung benar, anti double submit (tombol dikunci) | payment_dialog_test | 100 | PASS | test hijau |
| PAY-02 | Breakdown kas bersih | Sukses saja, bruto − kembalian | report_provider_test | 90 | PASS | definisi di layar |
| PRN-01 | Struk + tiket dapur + modifier | BT 58/80, reprint, fallback dapur→kasir | printer tests | 85 | PASS | fisik NOT VERIFIED |
| INV-01 | Bahan + resep + alert | Kode otomatis, HPP snapshot server | raw_material_test | 95 | PASS | test hijau |
| INV-02 | Opname/mutasi | Sesi + approval + audit | opname/stock_movement_test | 100 | PASS | test hijau |
| PUR-01 | Supplier + PO | CRUD + terima/batal | supplier/purchase_order_test | 90 | PASS | PO produk (ADAPT berikut) |
| FIN-01 | P&L + BEP + simulasi + target | 100% angka `/reports/intelligence` | finance_screen_test | 95 | PASS | tanpa uji produksi |
| FIN-02 | Laporan pembelian benar | Mapping aktual, tanpa "Tanpa nama" | purchase_report_test | 95 | PASS | test hijau |
| RPT-01 | Penjualan/kategori/metode | Filter 93 hari, badge truncasi jujur | report_provider_test | 90 | PASS | histori server |
| USR-01 | Pengguna + shift | Buka/tutup, selisih server | user/shift tests | 90 | PASS | tanpa shift_test khusus |
| OFF-01 | Queue + idempoten + migrasi v7 | Tanpa ganda/hilang/campur akun | offline_sync_test (13) | 95 | PASS | migrasi aman |
| SET-01 | Profil/bahasa/printer/cache | Tanpa menu mati | i18n_coverage_test | 100 | PASS | 800+ kunci |
| UI-01 | Brand #1769F5 + ikon/splash | Konsisten, responsif, tanpa overflow known | widget tests | 95 | PASS | tanpa uji perangkat |
| REL-01 | APK + AAB rilis | Build sukses, ID konsisten | build log | 90 | PASS | AAB 58.6 MB |

Target: semua scope-FLUTTER yang dapat diverifikasi otomatis = lulus.
BLOCKED eksternal: ORD-05 (merge), PRN-01 fisik, produksi live, perangkat.
