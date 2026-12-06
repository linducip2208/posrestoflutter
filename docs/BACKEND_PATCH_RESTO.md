# Backend Patch — Resto (meja, tipe order, dapur)

Flutter `posrestoflutter` sudah mengirim field resto secara **nullable +
backward-compat**. Backend retail lama tetap jalan (field diabaikan).
Untuk mengaktifkan fitur resto penuh, tambahkan migrasi + validasi ini.

## 1. Migrasi

```php
Schema::create('tables', function (Blueprint $t) {
  $t->id();
  $t->foreignId('outlet_id')->constrained()->cascadeOnDelete();
  $t->string('number'); // "12", "A3"
  $t->string('name')->nullable();
  $t->unsignedInteger('capacity')->default(4);
  $t->enum('status', ['available','occupied','reserved','dirty'])
    ->default('available');
  $t->foreignId('current_order_id')->nullable()->nullOnDelete();
  $t->timestamps();
  $t->unique(['outlet_id', 'number']);
});

Schema::table('orders', function (Blueprint $t) {
  $t->foreignId('table_id')->nullable()->nullOnDelete();
  $t->string('table_number')->nullable();
  $t->string('order_type')->default('dine_in'); // dine_in|takeaway|delivery|online
  $t->string('kitchen_status')->default('new'); // new|cooking|ready|served
  $t->text('note')->nullable();
  $t->string('waiter_name')->nullable();
});

Schema::table('order_items', function (Blueprint $t) {
  $t->text('note')->nullable(); // kitchen_note
  $t->string('kitchen_status')->default('new');
  $t->json('modifiers')->nullable(); // [{modifier_id,name,price,quantity}]
});

Schema::table('products', function (Blueprint $t) {
  $t->boolean('is_available')->default(true);
  $t->string('station')->nullable(); // kitchen|bar|dessert
  $t->unsignedInteger('preparation_minutes')->default(0);
});
```

## 2. Endpoint meja

```
GET  /api/v1/tables?outlet_id=1
POST /api/v1/tables/{id}/status  {status: available|occupied|reserved|dirty}
```

Respons `GET /tables`: `{data: [{id, number, name, capacity, status,
current_order_id}]}` — persis yang diparse `RestoTable.fromJson`.

## 3. Validasi order

- `order_type` wajib salah satu dari 4 nilai.
- `dine_in` wajib `table_id` atau `table_number`.
- `items[].note`, `items[].modifiers`, `note`, `table_id` boleh null
  (kompatibel retail lama).
- `kitchen_fire: true` = buat order tanpa pembayaran (open bill);
  server harus mengizinkan `payments: []` dan mengembalikan
  `payment_status: unpaid` + `kitchen_status: new`.
- `kitchen_status` hanya diubah oleh role dapur/kasir via
  `POST /orders/{id}/kitchen-status`.

## 4. Kontrak saat ini (Flutter → API)

`CartProvider.toOrderPayload()` mengirim:

```json
{
  "customer_id": 1,
  "order_type": "dine_in",
  "table_id": 3,
  "table_number": "A3",
  "note": "Level 3, es sedikit",
  "items": [
    {
      "product_id": 10,
      "product_variant_id": 1,
      "quantity": 2,
      "discount_percent": 0,
      "note": "tanpa bawang",
      "kitchen_note": "tanpa bawang",
      "modifiers": [{"name": "+Keju", "price": 5000, "quantity": 1}]
    }
  ]
}
```
