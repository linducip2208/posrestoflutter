import '../utils/safe_parse.dart';

class OrderItem {
  final int id;
  final int productId;
  final String productName;
  final int quantity;
  final double unitPrice;
  final double subtotal;

  /// Field resto (nullable agar kompatibel dengan backend retail lama).
  final String? note;
  final String? kitchenStatus;
  final String? variantName;

  OrderItem({
    required this.id,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    required this.subtotal,
    this.note,
    this.kitchenStatus,
    this.variantName,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: safeInt(json['id']),
      productId: safeInt(json['product_id']),
      productName: json['product'] is Map
          ? safeString(json['product']['name'])
          : safeString(json['product_name']),
      quantity: safeInt(json['quantity']),
      unitPrice: safeDouble(json['unit_price']),
      subtotal: safeDouble(json['subtotal']),
      note:
          json['note']?.toString() ??
          json['kitchen_note']?.toString() ??
          json['notes']?.toString(),
      kitchenStatus:
          json['kitchen_status']?.toString() ??
          json['status']?.toString(),
      variantName:
          (json['variant'] is Map
              ? json['variant']['name']?.toString()
              : json['variant_name']?.toString()),
    );
  }
}

class Order {
  final int id;
  final String orderNumber;
  final int? customerId;
  final String? customerName;
  final int outletId;
  final String? outletName;
  final String? cashierName;
  final String? queueNumber;
  final double subtotal;
  final double discountAmount;
  final double taxAmount;
  final double totalAmount;
  final String paymentStatus;
  final String orderStatus;
  final String createdAt;
  final List<OrderItem>? items;
  final List<Payment>? payments;

  /// Field resto (nullable, backward-compat).
  final int? tableId;
  final String? tableNumber;
  final String orderType;
  final String? kitchenStatus;
  final String? note;
  final String? waiterName;
  final double serviceChargeAmount;
  final double tipAmount;
  final double deliveryFee;
  final double depositAmount;
  final double remainingAmount;

  Order({
    required this.id,
    required this.orderNumber,
    this.customerId,
    this.customerName,
    required this.outletId,
    this.outletName,
    this.cashierName,
    this.queueNumber,
    required this.subtotal,
    required this.discountAmount,
    required this.taxAmount,
    required this.totalAmount,
    required this.paymentStatus,
    required this.orderStatus,
    required this.createdAt,
    this.items,
    this.payments,
    this.tableId,
    this.tableNumber,
    this.orderType = 'dine_in',
    this.kitchenStatus,
    this.note,
    this.waiterName,
    // Rincian finansial (dipakai layar laporan/BEP; fallback 0 bila
    // backend lama tidak mengirim).
    this.serviceChargeAmount = 0,
    this.tipAmount = 0,
    this.deliveryFee = 0,
    this.depositAmount = 0,
    this.remainingAmount = 0,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: safeInt(json['id']),
      orderNumber: safeString(json['order_number']),
      customerId: json['customer_id'] == null
          ? null
          : safeInt(json['customer_id']),
      customerName:
          json['customer_name']?.toString() ??
          (json['customer'] is Map
              ? safeString(json['customer']['name'], '')
              : null),
      outletId: safeInt(json['outlet_id']),
      outletName:
          json['outlet_name']?.toString() ??
          (json['outlet'] is Map
              ? safeString(json['outlet']['name'], '')
              : null),
      cashierName:
          json['cashier_name']?.toString() ??
          (json['user'] is Map ? safeString(json['user']['name'], '') : null),
      queueNumber: json['queue_number']?.toString(),
      subtotal: safeDouble(json['subtotal']),
      discountAmount: safeDouble(json['discount_amount']),
      taxAmount: safeDouble(json['tax_amount']),
      totalAmount: safeDouble(json['total_amount']),
      paymentStatus: safeString(json['payment_status'], 'unpaid'),
      orderStatus: safeString(json['order_status'], 'pending'),
      createdAt: safeString(json['created_at']),
      items: json['items'] is List
          ? (json['items'] as List)
                .whereType<Map<String, dynamic>>()
                .map(OrderItem.fromJson)
                .toList()
          : null,
      payments: json['payments'] is List
          ? (json['payments'] as List)
                .whereType<Map<String, dynamic>>()
                .map(Payment.fromJson)
                .toList()
          : null,
      tableId: json['table_id'] == null ? null : safeInt(json['table_id']),
      tableNumber:
          json['table_number']?.toString() ??
          (json['table'] is Map
              ? (json['table']['number']?.toString() ??
                    json['table']['name']?.toString())
              : null),
      orderType: safeString(
        json['order_type'] ?? json['type'],
        'dine_in',
      ),
      kitchenStatus: json['kitchen_status']?.toString(),
      note: json['note']?.toString() ?? json['notes']?.toString(),
      waiterName:
          json['waiter_name']?.toString() ??
          (json['waiter'] is Map
              ? safeString(json['waiter']['name'], '')
              : null),
      serviceChargeAmount: safeDouble(json['service_charge_amount']),
      tipAmount: safeDouble(json['tip_amount']),
      deliveryFee: safeDouble(json['delivery_fee']),
      depositAmount: safeDouble(json['deposit_amount']),
      remainingAmount: safeDouble(
        json['remaining_amount'] ?? json['remaining'],
      ),
    );
  }
}

class Payment {
  final int id;
  final int paymentMethodId;
  final String? methodName;
  final double amount;

  /// Kembalian tunai (backend mencatat terpisah; kas = amount - change).
  final double changeAmount;
  final String status;
  final String? paidAt;

  Payment({
    required this.id,
    required this.paymentMethodId,
    this.methodName,
    required this.amount,
    this.changeAmount = 0,
    required this.status,
    this.paidAt,
  });

  /// True bila pembayaran dihitung sebagai pemasukan kas.
  bool get countsAsCash =>
      status == 'success' ||
      status == 'confirmed' ||
      status == 'completed' ||
      status == 'paid';

  /// Nominal bersih masuk kas (bruto - kembalian, minimal 0).
  double get netAmount =>
      (amount - changeAmount) < 0 ? 0 : amount - changeAmount;

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: safeInt(json['id']),
      paymentMethodId: safeInt(json['payment_method_id']),
      methodName: json['payment_method'] is Map
          ? safeString(json['payment_method']['name'], '')
          : null,
      amount: safeDouble(json['amount']),
      changeAmount: safeDouble(
        json['change_amount'] ?? json['change'],
      ),
      status: safeString(json['status'], 'pending'),
      paidAt: json['paid_at']?.toString(),
    );
  }
}

