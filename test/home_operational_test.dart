import 'package:flutter_test/flutter_test.dart';
import 'package:pos_resto/models/order.dart';
import 'package:pos_resto/screens/home/home_screen.dart';

Order _order({
  required int id,
  String type = 'dine_in',
  String? kitchen,
}) {
  return Order(
    id: id,
    orderNumber: 'ORD-$id',
    outletId: 1,
    subtotal: 10000,
    discountAmount: 0,
    taxAmount: 0,
    totalAmount: 10000,
    paymentStatus: 'paid',
    orderStatus: 'completed',
    createdAt: '2026-12-08T10:00:00',
    orderType: type,
    kitchenStatus: kitchen,
  );
}

void main() {
  group('Dashboard operasional (agregat murni)', () {
    test('ringkas tipe pesanan', () {
      final orders = [
        _order(id: 1, type: 'dine_in'),
        _order(id: 2, type: 'dine_in'),
        _order(id: 3, type: 'takeaway'),
        _order(id: 4, type: 'delivery'),
      ];
      final s = summarizeOrderTypes(orders);
      expect(s['dine_in'], 2);
      expect(s['takeaway'], 1);
      expect(s['delivery'], 1);
      expect(s['online'], 0);
    });

    test('ringkas status dapur (null = baru)', () {
      final orders = [
        _order(id: 1),
        _order(id: 2, kitchen: 'cooking'),
        _order(id: 3, kitchen: 'ready'),
      ];
      final s = summarizeKitchen(orders);
      expect(s['new'], 1);
      expect(s['cooking'], 1);
      expect(s['ready'], 1);
      expect(s['served'], 0);
    });
  });
}
