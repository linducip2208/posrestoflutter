# POS RESTO — Known Limitations (FINALIZATION v3.00)

1. `POST /orders` open-bill (`payments:[]` + `kitchen_fire`) ditolak backend (422) — kirim ke dapur hanya berhasil bila kasir memilih pembayaran atau backend dipatch (Patch A di API Compatibility).
2. Modifier tanpa `modifier_option_id` valid ditolak — mitigasi alias di Flutter; pastikan ID modifier = option ID server.
3. `POST /orders/{id}/kitchen-status`, `GET /tables`, `POST /tables/{id}/status`, `GET/POST /recipes`, `GET /attendances/history`, `GET /reports/purchases` → 404. UI degradasi jujur (meja manual, rollback KDS, banner resep, fallback agregasi PO).
4. Field resto (`table_id/table_number/note(s)/waiter_name/kitchen_note` per item) lolos validasi tapi diabaikan server — tampil lokal/struk, belum persisten server.
5. `POST /raw-materials` wajib `code` + `unit_id` — wajib isi dari UI.
6. Brand AI (SD1.5) untuk logo/icon/splash **DITOLAK** (artefak teks, komposisi tidak layak) — brand final memakai vektor lokal; ilustrasi AI hanya kategori (`assets/ai/*.webp`).
7. Video promosi WAN ditunda (aset marketing terpisah, di luar APK).
