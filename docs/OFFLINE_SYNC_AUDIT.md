# OFFLINE SYNC AUDIT — POS Resto Flutter

## Skema (`pos_offline.db`, versi 7)
- `products` (+`product_variants`): outlet-aware + indeks; UPSERT tanpa hapus massal.
- `payment_methods`: kolom `outlet_id`/`user_id` (v7); tulis hapus per-scope.
- `offline_orders`: `client_uuid`, `payload`, `user_id`/`outlet_id` (v7),
  `synced`, `attempts` (maks 10), `last_error`, `last_attempt_at`, indeks owner.

## Migrasi (aman, tanpa DELETE antrean)
v2 tabel order → v3 outlet-aware → v4 `last_attempt_at` → v5 payment_methods →
v6 kolom resto → v7 kolom owner. Semua `IF NOT EXISTS` / cek PRAGMA.
Diuji: migrasi + isolasi + hapus-cache-tanpa-hapus-antrean.

## Alur
- Queue: payload + `client_uuid` stabil (fingerprint item + outlet) + tag pemilik.
- Sync: batch ≤50, loop sampai habis; sukses hanya `created`/`duplicate`;
  422 → attempts+1 + `last_error` + backoff; jaringan mati → tanpa penalti.
- Scope: hanya antrean sesi aktif yang terkirim; legacy NULL tetap ikut.
- Logout: sesi dibersihkan + katalog dihapus; antrean tetap bertanda.
- Manual: layar Sinkronisasi (retry, reset gagal, hapus item mustahil).

## Skenario teruji (unit/widget mock)
Internet mati sebelum/saat transaksi, timeout, 422, 500, duplikat UUID,
retry berulang, ganti outlet/akun, sync >50, payload rusak, backoff,
reset manual. Force-close/restart perangkat: DB persisten (SQLite file);
tidak diuji fisik (NOT VERIFIED) namun tidak ada DELETE di jalur migrasi.

## Jaminan
- Tanpa klaim lunas sebelum konfirmasi server (pesan eksplisit di UI).
- Tanpa duplikasi: idempotensi `client_uuid` + tombol bayar dikunci.
- Tanpa hilang: antrean hanya hilang via hapus manual eksplisit kasir.
