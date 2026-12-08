# POS RESTO — API Compatibility (FINALIZATION v3.00)

Base URL: `https://posresto.whitelabel.co.id/api/v1` (`lib/config/api_config.dart`).

## Cocok (✅)
Auth/outlet, categories/products/barcode, payment-methods, units, customer-groups, customers+deposits, orders today/history/detail, refund, shifts open/close, inventory forecast, opname, transfer, stock-movements, raw-materials (GET/PUT), returns, held-carts (minor: kirim `quantity`+`qty`), installments, discounts, loyalty, users/roles, attendance clock, reports sales/stock/finance, PO + suppliers.

## Beda / Blocked (⚠️/❌)
| Endpoint | Status | Catatan |
|---|---|---|
| `POST /orders` (+`sync-batch`) | ⚠️ kritis | `payments min:1` menolak open-bill; modifiers wajib `modifier_option_id`; field resto diabaikan |
| `POST /orders/{id}/kitchen-status` | ❌ 404 | KDS optimistic + rollback |
| `GET /tables`, `POST /tables/{id}/status` | ❌ 404 | Degradasi: meja manual |
| `GET/POST /recipes` | ❌ 404 | Banner jujur di UI |
| `GET /attendances/history` | ❌ 404 | Layar absensi disembunyikan dari nav |
| `GET /reports/purchases` | ❌ 404 | Fallback agregasi PO |
| `POST /raw-materials` | ⚠️ | `code`+`unit_id` wajib |

## Perubahan Flutter v3.00 (tanpa ubah kontrak backend)
- `ItemModifier.toJson` mengirim `modifier_option_id` (=`modifier_id`) + `modifier_id`.
- `_HoldFormDialog` mengirim `quantity` + `qty`.
- `CartProvider.toOrderPayload` tetap nullable (kompatibel backend lama).
- Tidak ada endpoint palsu; aksi tak didukung tidak ditampilkan atau diberi pesan jujur.
