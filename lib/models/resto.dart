import '../utils/safe_parse.dart';

/// Tipe order khas resto. Nilai string diselaraskan dengan kontrak backend
/// (`dine_in`, `takeaway`, `pickup`, `delivery`, `online`).
enum RestoOrderType {
  dineIn('dine_in', 'Dine In'),
  takeaway('takeaway', 'Takeaway'),
  pickup('pickup', 'Pickup'),
  delivery('delivery', 'Delivery'),
  online('online', 'Online');

  final String value;
  final String label;
  const RestoOrderType(this.value, this.label);

  static RestoOrderType fromValue(dynamic v) {
    final s = v?.toString() ?? 'dine_in';
    for (final t in RestoOrderType.values) {
      if (t.value == s) return t;
    }
    // Kompatibel backend lama: walk_in/counter dianggap dine-in tanpa meja
    // khusus (meja tetap wajib dipilih manual bila diperlukan).
    if (s == 'walk_in' || s == 'counter') return RestoOrderType.dineIn;
    return RestoOrderType.dineIn;
  }
}

/// Status meja resto.
enum TableStatus {
  available('available', 'Kosong'),
  occupied('occupied', 'Terisi'),
  reserved('reserved', 'Reservasi'),
  dirty('dirty', 'Kotor');

  final String value;
  final String label;
  const TableStatus(this.value, this.label);

  static TableStatus fromValue(dynamic v) {
    final s = v?.toString() ?? 'available';
    for (final t in TableStatus.values) {
      if (t.value == s) return t;
    }
    return TableStatus.available;
  }
}

/// Status dapur per order/item (KDS sederhana).
class KitchenStatus {
  static const String newest = 'new';
  static const String cooking = 'cooking';
  static const String ready = 'ready';
  static const String served = 'served';

  static String label(String? v) {
    switch (v) {
      case cooking:
        return 'Dimasak';
      case ready:
        return 'Siap Saji';
      case served:
        return 'Disajikan';
      case newest:
      default:
        return 'Baru';
    }
  }
}

class RestoTable {
  final int id;
  final String number;
  final String? name;
  final int capacity;
  final TableStatus status;
  final int? currentOrderId;

  /// Sesi meja aktif (untuk pindah meja via `/resto/sessions/{id}/transfer`).
  final int? sessionId;

  RestoTable({
    required this.id,
    required this.number,
    this.name,
    this.capacity = 4,
    this.status = TableStatus.available,
    this.currentOrderId,
    this.sessionId,
  });

  String get displayName => name?.isNotEmpty == true ? name! : 'Meja $number';

  factory RestoTable.fromJson(Map<String, dynamic> json) {
    return RestoTable(
      id: safeInt(json['id']),
      number: safeString(
        json['number'] ?? json['table_number'] ?? json['name'],
        '-',
      ),
      name: json['name']?.toString(),
      capacity: safeInt(json['capacity'], 4),
      status: TableStatus.fromValue(json['status']),
      currentOrderId: json['current_order_id'] == null
          ? null
          : safeInt(json['current_order_id']),
      sessionId: json['session_id'] == null
          ? null
          : safeInt(json['session_id']),
    );
  }
}

/// Modifier/addon per item (mis. +Keju, Extra Sambal, Level Pedas).
class ItemModifier {
  final int? id;
  final String name;
  final double price;
  int quantity;

  ItemModifier({
    this.id,
    required this.name,
    this.price = 0,
    this.quantity = 1,
  });

  double get subtotal => price * quantity;

  Map<String, dynamic> toJson() => {
    'modifier_id': id,
    // Alias kompatibilitas backend posresto: validasi mewajibkan
    // `modifiers.*.modifier_option_id`. Kirim dua-duanya agar kontrak
    // resto (modifier_id) dan kontrak backend (modifier_option_id) lolos.
    'modifier_option_id': id,
    'name': name,
    'price': price,
    'quantity': quantity,
  };

  factory ItemModifier.fromJson(Map<String, dynamic> json) {
    return ItemModifier(
      id: json['modifier_id'] == null && json['id'] == null
          ? null
          : safeInt(json['modifier_id'] ?? json['id']),
      name: safeString(json['name'], 'Tambahan'),
      price: safeDouble(json['price']),
      quantity: safeInt(json['quantity'], 1),
    );
  }
}

