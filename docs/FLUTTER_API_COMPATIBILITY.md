# FLUTTER API COMPATIBILITY (backend READ ONLY)

Base: `https://posresto.whitelabel.co.id/api/v1` (`ApiConfig`; override
`--dart-define=API_BASE_URL=`). Backend dibaca dari `routes/api.php` +
controller aktual — tanpa edit backend.

## Endpoint dipakai Flutter → status kontrak
| Method + Path | Auth | Payload inti | Response dipakai | Status |
|---|---|---|---|---|
| POST /login | — | email,password | token,user | ✅ |
| GET /user, /outlets, POST /logout | Bearer | — | user/outlet | ✅ |
| GET /categories, /products, POST /products/barcode | Bearer | search,category_id,per_page | katalog+varian | ✅ |
| GET /resto/menu?channel= | Bearer | channel | modifiers resmi per produk | ✅ |
| GET /payment-methods | Bearer | — | metode (cache per outlet) | ✅ |
| POST /orders | Bearer+pos | items, payments, order_type, order_channel, table_*, note*, waiter_name, client_uuid, kitchen_fire | order + items + payments | ✅ (butuh patch v3.01 di server) |
| POST /orders/sync-batch | Bearer | orders[≤50] | created/duplicate → synced | ✅ |
| POST /orders/{id}/refund | Bearer | items[{order_item_id,quantity}], | return + stok | ✅ manajerial |
| POST /orders/{id}/split | Bearer | moves, payments[] | child order | ✅ |
| POST /orders/{id}/kitchen-status | Bearer | kitchen_status | tickets maju | ✅ patch; rollback bila 404 |
| GET /orders/today|history, /orders/{id} | Bearer | outlet_id, dates | list + detail | ✅ |
| GET /tables, POST /tables/{id}/status | Bearer | outlet_id / status | flat + session_id | ✅ patch |
| POST /resto/sessions/{id}/transfer | Bearer | dining_table_id | sesi pindah | ✅ |
| GET /held-carts, POST, resume, DELETE | Bearer | outlet,label,items | hold/resume | ✅ |
| POST /shifts/open|close, GET /shifts | Bearer | outlet, kas | status shift home | ✅ |
| GET /inventory/forecast | Bearer | weeks,outlet_id | low_stock | ✅ |
| GET|POST /raw-materials, PUT | Bearer | code/unit opsional | bahan + auto-code | ✅ patch |
| GET\|POST /recipes | Bearer | product_id,items[] | resep + HPP | ✅ patch |
| GET /stock-opnames|transfers|movements | Bearer | — | ✅ |
| GET /reports/sales|stock|finance|purchases|intelligence | Bearer+lap | ringkasan | ✅ (finance.net tidak dipakai laba) |
| GET /suppliers, /purchase-orders | Bearer | — | supplier + PO | ✅ |
| GET /customers, /deposits, /loyalty/*, /discounts, /customer-groups | Bearer | — | CRM read-only | ✅ |
| GET /users, /roles, /attendances/* | Bearer | — | tim + histori | ✅ |

## Batasan kontrak yang dipatuhi Flutter
- Harga/diskon/pajak/service: otoritas server; client kirim item + persen.
- Modifier: hanya ID opsi resmi; ad-hoc ditolak 422 (diuji eksplisit).
- Grup modifier wajib backend tetap ditegakkan (validasi picker min 1; max
  detail ikut server).
- `order_type`/`order_channel` valid backend (dine_in/takeaway/pickup/
  delivery/online + fallback walk_in/counter).
- Item modifier & change_amount tidak diekspos order detail → tiket memakai
  snapshot kasir (didokumentasikan, bukan data palsu).
- Endpoint fiktif: NOL. Merge meja: tidak tersedia → BLOCKED, tidak dibuat.

## Error yang ditangani
200/201 sukses; 401 expire+login ulang; 403 pesan izin; 404 degradasi jujur
(meja manual, resep kosong, fallback PO lokal); 422 tampil + antre tetap;
429/500 retry/backoff; timeout/DNS → antre offline; JSON tak valid → error
aman tanpa crash. Tidak ada silent success.
