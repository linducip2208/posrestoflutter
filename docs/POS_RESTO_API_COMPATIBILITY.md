# POS RESTO — API Compatibility (FINALIZATION v3.01 — backend dipatch)

Base URL: `https://posresto.whitelabel.co.id/api/v1` (`lib/config/api_config.dart`).
Backend: `posresto` + patch compat (lihat `docs/BACKEND_MOBILE_COMPAT.md` di repo backend).

## Cocok (✅)
Auth/outlet, categories/products/barcode, payment-methods, units, customer-groups,
customers+deposits, orders today/history/detail, refund, shifts open/close,
inventory forecast, opname, transfer, stock-movements, raw-materials, returns,
held-carts, installments, discounts, loyalty, users/roles, attendance clock,
reports sales/stock/finance, PO + suppliers.
**Baru didukung setelah patch backend v3.01:**
open-bill (`payments:[]` + `kitchen_fire`), alias resto
(`table_id/table_number/note(s)/waiter_name/kitchen_note/modifier_id`),
`POST /orders/{id}/kitchen-status`, `GET /tables` + `POST /tables/{id}/status`,
`GET|POST /recipes`, `GET /attendances/history`, `GET /reports/purchases`,
`order_type` resto default, `POST /raw-materials` tanpa `code`/`unit_id`.

## Beda / batasan sisa (⚠️)
| Area | Status | Catatan |
|---|---|---|
| Modifier ad-hoc (tanpa `modifier_option_id` terdaftar) | ⚠️ ditolak | Opsi harus didaftarkan di backend; POS belum punya UI modifier |
| Grup modifier wajib per produk | ⚠️ | Aturan katalog backend berlaku bila produk punya grup wajib |
| Field `table_number` | ⚠️ | Lookup `name/code` per outlet; isi `table_id` bila ragu |
| `waiter_name` | ⚠️ | Disimpan sebagai tag di `order_notes` (tanpa kolom sendiri) |

## Perubahan Flutter yang tetap berlaku
- `ItemModifier.toJson` mengirim `modifier_option_id` (=`modifier_id`).
- Hold-cart mengirim `quantity` + `qty` (server juga menormalisasi).
- `CartProvider.toOrderPayload` tetap nullable (kompatibel mundur).
- Tidak ada endpoint palsu; aksi tak didukung tidak ditampilkan atau diberi pesan jujur.
