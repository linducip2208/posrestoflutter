import 'package:flutter/material.dart';

import '../models/product.dart';
import '../utils/formatters.dart';

import '../models/resto.dart';

class CartItem {
  final Product product;

  /// Varian terpilih (null bila produk tanpa varian).
  final ProductVariant? variant;
  int quantity;
  double discountPercent;

  /// Catatan dapur per baris (mis. "es sedikit", "tanpa bawang") +
  /// modifier/addon resto.
  String? note;
  final List<ItemModifier> modifiers;

  CartItem({
    required this.product,
    this.variant,
    this.quantity = 1,
    this.discountPercent = 0,
    this.note,
    List<ItemModifier>? modifiers,
  }) : modifiers = modifiers ?? [];

  /// Identitas baris keranjang: produk + varian + catatan + modifier.
  /// Catatan/modifier berbeda = baris berbeda (jangan digabung).
  String get lineKey {
    final modKey = modifiers.map((m) => '${m.id}:${m.name}:${m.price}').join(',');
    return '${product.id}:${variant?.id ?? 0}:$note:$modKey';
  }

  double get unitPrice {
    final base = variant != null && variant!.sellingPrice > 0
        ? variant!.sellingPrice
        : product.sellingPrice;
    final mods = modifiers.fold<double>(0, (s, m) => s + m.subtotal);
    // Modifier dihitung per 1 qty item (mis. +Keju 5rb x 2 item = 10rb).
    return base + mods;
  }

  double get lineSubtotal => unitPrice * quantity;
  double get discountAmount => lineSubtotal * (discountPercent / 100);
  double get subtotal => lineSubtotal - discountAmount;

  String get displayName =>
      variant == null ? product.name : '${product.name} · ${variant!.name}';
}

/// Keranjang kasir.
///
/// Aturan uang mengikuti server (sumber kebenaran):
/// - Diskon hanya per item (`discount_percent`) — API tidak menerima diskon
///   total transaksi manual, jadi tidak dihitung di klien.
/// - Pajak default 0 karena API checkout mobile selalu menghitung tanpa pajak
///   (`use_tax=false`). Menampilkan pajak fiktif membuat pembayaran kurang.
class CartProvider extends ChangeNotifier {
  static const int maxQuantity = 999; // batas validasi server: 1..1000

  final List<CartItem> _items = [];
  double _taxPercent = 0;
  int? _customerId;
  String? _customerName;

  /// State resto.
  RestoOrderType _orderType = RestoOrderType.dineIn;
  RestoTable? _table;
  String? _orderNote;
  String? _waiterName;

  RestoOrderType get orderType => _orderType;
  RestoTable? get table => _table;
  String? get orderNote => _orderNote;
  String? get waiterName => _waiterName;

  List<CartItem> get items => List.unmodifiable(_items);
  double get taxPercent => _taxPercent;
  int? get customerId => _customerId;
  String? get customerName => _customerName;
  int get itemCount => _items.length;
  int get totalQuantity => _items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal {
    return _items.fold(0, (sum, item) => sum + item.lineSubtotal);
  }

  double get itemDiscounts {
    return _items.fold(0, (sum, item) => sum + item.discountAmount);
  }

  double get totalDiscountAmount => itemDiscounts;

  double get taxableBase => subtotal - totalDiscountAmount;

  double get taxAmount => taxableBase * _taxPercent / 100;

  double get totalAmount => taxableBase + taxAmount;

  String get subtotalFormatted => Fmt.rupiah(subtotal);
  String get totalFormatted => Fmt.rupiah(totalAmount);

  void addItem(
    Product product, {
    ProductVariant? variant,
    String? note,
    List<ItemModifier>? modifiers,
  }) {
    final probe = CartItem(
      product: product,
      variant: variant,
      note: note,
      modifiers: modifiers,
    );
    final key = probe.lineKey;
    final existing = _items.where((item) => item.lineKey == key);
    if (existing.isNotEmpty) {
      if (existing.first.quantity < maxQuantity) {
        existing.first.quantity++;
      }
    } else {
      _items.add(probe);
    }
    notifyListeners();
  }

  void removeItem(int index) {
    if (index >= 0 && index < _items.length) {
      _items.removeAt(index);
      notifyListeners();
    }
  }

  void updateQuantity(int index, int qty) {
    if (index >= 0 && index < _items.length) {
      if (qty <= 0) {
        _items.removeAt(index);
      } else if (qty > maxQuantity) {
        _items[index].quantity = maxQuantity;
      } else {
        _items[index].quantity = qty;
      }
      notifyListeners();
    }
  }

  void updateDiscount(int index, double percent) {
    if (index >= 0 && index < _items.length) {
      _items[index].discountPercent = percent.clamp(0, 100);
      notifyListeners();
    }
  }

  void setTaxPercent(double percent) {
    _taxPercent = percent < 0 ? 0 : percent;
    notifyListeners();
  }

  void setCustomer(int? id, String? name) {
    _customerId = id;
    _customerName = name;
    notifyListeners();
  }

  void setOrderType(RestoOrderType type) {
    _orderType = type;
    if (type != RestoOrderType.dineIn) _table = null;
    notifyListeners();
  }

  void setTable(RestoTable? table) {
    _table = table;
    notifyListeners();
  }

  void setOrderNote(String? note) {
    _orderNote = note?.trim().isEmpty == true ? null : note?.trim();
    notifyListeners();
  }

  void setItemNote(int index, String? note) {
    if (index >= 0 && index < _items.length) {
      final v = note?.trim();
      _items[index].note = v == null || v.isEmpty ? null : v;
      notifyListeners();
    }
  }

  /// Ganti modifier satu baris (baris lain tidak berubah posisi).
  void setItemModifiers(int index, List<ItemModifier> modifiers) {
    if (index >= 0 && index < _items.length) {
      _items[index].modifiers
        ..clear()
        ..addAll(modifiers);
      notifyListeners();
    }
  }

  void clear() {
    _items.clear();
    _taxPercent = 0;
    _customerId = null;
    _customerName = null;
    _table = null;
    _orderNote = null;
    _orderType = RestoOrderType.dineIn;
    notifyListeners();
  }

  Map<String, dynamic> toOrderPayload() {
    // Sumber kebenaran = server: total/diskon/pajak dihitung ulang di
    // CheckoutService. Client hanya kirim item + varian + diskon% per item
    // + field resto (nullable agar backend retail lama tetap jalan).
    // order_channel mengikuti tipe order (kontrak backend: walk_in, dine_in,
    // takeaway, pickup, delivery, qr, counter, waiter, online).
    return {
      'customer_id': _customerId,
      'order_type': _orderType.value,
      'order_channel': _orderType.value,
      'table_id': _table?.id,
      'table_number': _table?.number,
      'note': _orderNote,
      'notes': _orderNote,
      'waiter_name': _waiterName,
      'items': _items
          .map(
            (item) => {
              'product_id': item.product.id,
              'product_variant_id': item.variant?.id,
              'quantity': item.quantity,
              'discount_percent': item.discountPercent,
              'note': item.note,
              'kitchen_note': item.note,
              if (item.modifiers.isNotEmpty)
                'modifiers': item.modifiers.map((m) => m.toJson()).toList(),
            },
          )
          .toList(),
    };
  }
}

