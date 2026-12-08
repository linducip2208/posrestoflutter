# POS RESTO — UI/UX Audit (FINALIZATION v3.00)

## Design system (dipertahankan, sudah resto)
`AppColors`: primary navy `#2563EB`, accent orange `#F59E0B`, success/warning/error, light `#F8FAFC` + dark mode. `AppRadius`, `AppSpacing`, `AppTheme` Material3: AppBar biru, card border, input filled, tombol 48px, bottom-sheet resto. Satu sumber kebenaran — tidak ada hardcode warna di screen baru.

## Hasil audit layar
- Splash/login/outlet: sudah resto (logo baru menggantikan placeholder pada langkah aset).
- Beranda: ringkas (omzet/transaksi/avg/belum-lunas + aksi Meja/Dapur/Transaksi/Riwayat + stok menipis + transaksi terakhir). Jujur saat offline/error.
- POS: cepat (search debounce, grid kategori, kartu menu foto+harga+status, cart sheet, resto bar tipe/meja/note, checkout bar). Toggle cicilan dihapus.
- Meja: denah + status + long-press ubah status (graceful bila 404).
- KDS: font besar, warna status, tombol Muali/Siap/Disajikan, sort baru-dulu, polling hemat.
- Order/history/detail: filter periode, cetak ulang, tiket dapur, refund manajerial.
- Laporan: chart + top produk + export; fallback jujur bila endpoint tak ada.
- Inventori: bahan baku + opname + mutasi + supplier/PO (label resto; migrasi PO→bahan baku berikutnya).
- Shift/printer/settings/profile/about: operasional + dual printer + info server jujur.
- More: seksi Resto di atas; Cicilan/Absensi/Transfer/duplikat Hold dihapus dari nav; deposit digate manajerial.

## Aksesibilitas/responsif
Max-width 760 (beranda), grid adaptif, touch target ≥46, keyboard-safe, empty/error/loading states di semua layar resto utama.
