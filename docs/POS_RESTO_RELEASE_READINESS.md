# POS RESTO — Release Readiness (FINALIZATION v3.01)

- [x] Identitas POS Resto (logo "POSRetail" dihapus; base URL `https://posresto.whitelabel.co.id/api/v1`)
- [x] Navigasi retail disembunyikan (cicilan, absensi, transfer, duplikat hold, toggle kasbon, deposit non-manajer)
- [x] Patch backend compat (open-bill, alias resto, kitchen-status, tables, recipes, history, purchases, raw-material opsional)
- [x] `flutter analyze` bersih; `flutter test` 133/133
- [x] `flutter build apk --debug` — sukses
- [x] `flutter build apk --release` — sukses (78.6 MB)
- [x] Launcher icon + splash per-density dari brand baru; placeholder kategori AI terhubung
- [x] Video promosi WAN lokal (`marketing/posresto_promo.mp4`, 439 KB)
- [ ] Uji perangkat + backend produksi — BUTUH perangkat (NOT VERIFIED)
- Keputusan sementara: **GO untuk QA/internal** (backend patch + APK). GO penuh setelah verifikasi perangkat.
