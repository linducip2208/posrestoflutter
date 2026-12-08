# Changelog — POS Resto Flutter

## v4.00 (2026-12-08) — Commercial release candidate
- Modifier resto menyeluruh: model grup/opsi resmi, merge `/resto/menu`,
  picker required/max, payload `modifier_option_id` (+test).
- Split bill: pilih item + bayar struk anak via `/orders/{id}/split` (+test).
- Pindah meja: transfer sesi + `session_id` di `/tables` (+test, backend).
- Finansial & BEP: layar P&L/simulasi/target dari `/reports/intelligence` (+test).
- Perbaikan finansial: mapping purchases aktual, kas bersih (tanpa kembalian),
  field service/tip/delivery/deposit di `Order`.
- Offline v7: scope user/outlet antrean + cache bayar, hapus cache saat logout,
  fingerprint sertakan outlet (+test).
- Brand: primer `#1769F5` (aplikasi + Android + ikon/splash regenerasi).
- Dokumen: FINAL_AUDIT, FEATURE_MATRIX, API_COMPATIBILITY, TEST_REPORT,
  RELEASE_CHECKLIST. i18n: +50 kunci EN.

## v3.01 (2026-12-08)
- Backend compat unblocked (open-bill, alias, kitchen-status, tables, recipes,
  history, purchases); launcher icons; placeholder AI; video promo; 133 test.

## v3.00 (2026-12-08)
- Resto-first: hide nav retail, rebrand POS Resto, payload backend-compat,
  129 test hijau, APK debug+release.
