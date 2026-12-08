# POS RESTO — Release Readiness (FINALIZATION v3.00)

- [x] Identitas POS Resto (logo "POSRetail" dihapus; base URL `https://posresto.whitelabel.co.id/api/v1`)
- [x] Navigasi retail disembunyikan (cicilan, absensi, transfer, duplikat hold, toggle kasbon, deposit non-manajer)
- [x] Kontrak backend dipatuhi (tanpa endpoint palsu; alias `modifier_option_id`, `quantity`+`qty`)
- [x] `flutter analyze` bersih; `flutter test` 129/129
- [x] `flutter build apk --debug` — sukses (`build/app/outputs/flutter-apk/app-debug.apk`)
- [x] `flutter build apk --release` — sukses (`build/app/outputs/flutter-apk/app-release.apk`, 78.6 MB)
- [ ] Uji perangkat + backend live — BUTUH perangkat (NOT VERIFIED)
- Keputusan sementara: **CONDITIONAL GO** (rilis internal/QA). GO penuh setelah build release hijau + verifikasi perangkat + patch backend /tables + kitchen-status bila KDS real-time wajib.
