# SECURITY AUDIT — POS Resto Flutter

## Temuan & status
| # | Area | Temuan | Status |
|---|---|---|---|
| 1 | Token | `flutter_secure_storage`, mirror memori, hapus saat logout/401 | AMAN |
| 2 | Session expiry | 401 → debounce + `expireSession` + ke login; tanpa loop | AMAN |
| 3 | Isolasi akun | Antrean + cache bayar ditandai user/outlet; hanya pemilik yang sync | DIPERBAIKI v-final (diuji) |
| 4 | Isolasi outlet | Query/cache per outlet; ganti outlet refresh; hapus cache saat logout | DIPERBAIKI v-final (diuji) |
| 5 | Logout | Hapus token + outlet + katalog cache; antrean tetap (bertanda) | AMAN (by design) |
| 6 | Permission Android | internet, kamera/BLE opsional, BT; tanpa lokasi >30 | AMAN + minimal |
| 7 | Manifest | Satu exported `MainActivity` (launcher, wajib); tanpa deep-link/provider | AMAN |
| 8 | Network | HTTPS produksi; HTTP hanya contoh dev + cek skema gambar | AMAN |
| 9 | Secret | Tanpa API key/password/signing key di repo; keystore gitignored | AMAN |
| 10 | Log | Tanpa token/password di log; error antrean tampil tanpa rahasia | AMAN |
| 11 | Validasi | UI tidak gantikan server; 403/422 tampil; role server otoritatif | AMAN |
| 12 | Dependency | Versi terkunci `pubspec.lock`; audit: tanpa upgrade membabi buta | DIPANTAU |

## Risiko sisa
- Perangkat root/malware di luar kendali aplikasi (disarankan MDM restoran).
- Backup cloud perangkat bisa membawa DB SQLite (terima sebagai risiko ritel).
