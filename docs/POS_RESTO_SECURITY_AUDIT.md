# POS RESTO — Security Audit (FINALIZATION v3.00)

- Token: `flutter_secure_storage` + `SecureTokenStorage`; logout menghapus token; transaksi antre tetap di perangkat (SQLite) — eksplisit di pesan logout.
- Otorisasi: server otoritatif (401/403 ditangani `ApiException`); `menuVisibleForRole` hanya UX-hiding. Unknown role → fail-open (tampil semua) agar tidak terkunci, server menegakkan 403. Dapur/waiter tidak melihat menu gudang/laporan/manajerial.
- Deposit: hanya owner/admin/manager di UI; endpoint tetap menegakkan peran.
- Idempotensi: `client_uuid` per payload order + offline queue; retry tidak menggandakan (sync-batch mengikuti aturan yang sama).
- Jaringan: timeout 15 dtk, retry backoff offline, tidak ada silent failure; error berbahasa pengguna.
- Data: tanpa CDN; aset lokal; tanpa kirim source/bisnis ke layanan eksternal (AI lokal ComfyUI saja).
- Transport: HTTPS produksi; HTTP polos hanya debug emulator.
