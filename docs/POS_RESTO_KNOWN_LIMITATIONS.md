# POS RESTO — Known Limitations (FINALIZATION v3.01)

1. Open-bill (`payments:[]` + `kitchen_fire`) kini didukung backend (order `pending`,
   tiket dapur di-route otomatis). Perlu backend versi patch — server lama 422.
2. `kitchen-status`, `/tables`, `/recipes`, `/attendances/history`,
   `/reports/purchases` kini tersedia di backend patch. Server lama: 404 dengan
   degradasi jujur di UI (meja manual, rollback KDS, banner resep, fallback PO).
3. Modifier ad-hoc tanpa `modifier_option_id` terdaftar tetap 422 — daftarkan opsi
   di backend; POS belum punya UI pemilih modifier.
4. `waiter_name` disimpan sebagai tag di `order_notes` (tanpa kolom sendiri).
5. Brand AI (SD1.5) untuk logo/icon/splash **DITOLAK** — brand final memakai vektor
   lokal; ilustrasi AI hanya kategori (`assets/ai/*.webp`).
6. Video promosi tersedia sebagai aset marketing terpisah (`marketing/posresto_promo.mp4`,
   439 KB, WAN 2.1 lokal) — tidak dibundel ke APK.
