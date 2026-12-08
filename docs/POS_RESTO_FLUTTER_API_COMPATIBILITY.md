# POS RESTO FLUTTER — API Compatibility v4.00

Base: `https://posresto.whitelabel.co.id/api/v1` (satu sumber: `ApiConfig`).
Backend: `posresto` + patch compat v3.01 (open-bill, alias resto, kitchen-status,
tables, recipes, history, purchases) + v4.00 (`session_id` di `/tables`).

## Matriks endpoint (dipakai Flutter → status backend)

| Flutter | Backend | Catatan |
|---|---|---|
| POST /login, GET /user, GET /outlets, POST /logout | ✅ | Sanctum + ability pos-access |
| GET /categories, /products, /products/barcode | ✅ | Katalog + varian + stok |
| GET /resto/menu?channel= | ✅ | Modifier grup+opsi resmi → picker |
| GET /payment-methods | ✅ | Cache per outlet (v4.00) |
| POST /orders (+kitchen_fire, alias) | ✅ | Pending didukung pasca-patch |
| POST /orders/sync-batch | ✅ | Idempoten client_uuid |
| POST /orders/{id}/refund | ✅ | Manajerial |
| POST /orders/{id}/split | ✅ | UI split + bayar (v4.00) |
| POST /orders/{id}/kitchen-status | ✅ | Patch v3.01; rollback bila 404 |
| GET /tables, POST /tables/{id}/status | ✅ | Flat + session_id (v4.00) |
| POST /resto/sessions/{id}/transfer | ✅ | UI pindah meja (v4.00) |
| GET /held-carts, POST, resume, DELETE | ✅ | qty/quantity dua arah |
| POST /shifts/open|close | ✅ | — |
| GET /inventory/forecast | ✅ | Stok menipis |
| GET/POST /raw-materials, PUT | ✅ | code/unit opsional |
| GET/POST /recipes | ✅ | Alias ringan (v3.01) |
| GET /returns, POST, approve/reject | ✅ | Manajerial |
| GET /installments, POST pay | ✅ | Disembunyikan dari nav |
| GET /discounts, /loyalty/*, /customer-groups | ✅ | Read-only mobile |
| GET\|POST /customers, /deposits | ✅ | Deposit digate manajer |
| GET /stock-opnames, /stock-transfers, /stock-movements | ✅ | Transfer disembunyikan nav |
| GET /suppliers, /purchase-orders (+receive/order/cancel) | ✅ | PO produk (ADAPT berikut) |
| GET /reports/sales|stock|finance|purchases | ✅ | purchases dari patch |
| GET /reports/intelligence | ✅ | Layar Finansial & BEP (v4.00) |
| GET /reports/break-even | ✅ | Tersedia, belum dipakai UI |
| GET /attendances/*, /users, /roles | ✅ | Absensi disembunyikan nav |

## Aturan kontrak (dipatuhi)
- Tanpa endpoint palsu; tanpa ubah response existing; tambahan aditif.
- Harga/diskon/pajak otoritas server; client kirim item + persen.
- Modifier hanya ID opsi resmi; ad-hoc ditolak 422 (dipahami + diuji).
- Idempotensi `client_uuid` di semua jalur tulis + offline.
