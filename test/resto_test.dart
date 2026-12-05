import 'package:flutter_test/flutter_test.dart';
import 'package:pos_resto/models/product.dart';
import 'package:pos_resto/models/resto.dart';
import 'package:pos_resto/providers/cart_provider.dart';

Product _menu({required int id, bool available = true, int stock = 10}) {
  return Product(
    id: id,
    name: 'Menu $id',
    sellingPrice: 25000,
    currentStock: stock,
    isAvailable: available,
  );
}

void main() {
  group('Resto domain', () {
    test('order type default dine_in, takeaway tanpa meja', () {
      final cart = CartProvider();
      expect(cart.orderType, RestoOrderType.dineIn);
      cart.setOrderType(RestoOrderType.takeaway);
      expect(cart.orderType, RestoOrderType.takeaway);
      expect(cart.table, isNull);
    });

    test('meja manual tersimpan + payload resto terkirim', () {
      final cart = CartProvider();
      cart.addItem(_menu(id: 1));
      cart.setTable(
        RestoTable(id: 0, number: '12', status: TableStatus.occupied),
      );
      cart.setOrderNote('Level 3, es sedikit');
      final payload = cart.toOrderPayload();
      expect(payload['order_type'], 'dine_in');
      expect(payload['table_number'], '12');
      expect(payload['note'], 'Level 3, es sedikit');
      final item = (payload['items'] as List).first as Map;
      expect(item['kitchen_note'], isNull); // belum ada note per item
    });

    test('note + modifier beda = baris terpisah', () {
      final cart = CartProvider();
      final p = _menu(id: 5);
      cart.addItem(p);
      cart.addItem(
        p,
        note: 'tanpa bawang',
        modifiers: [ItemModifier(name: '+Keju', price: 5000)],
      );
      expect(cart.items.length, 2);
      expect(cart.items[1].unitPrice, 30000);
    });

    test('menu tidak tersedia tidak sellable', () {
      expect(_menu(id: 1, available: false).sellableNow, isFalse);
      expect(_menu(id: 2, available: true, stock: 0).sellableNow, isFalse);
      expect(_menu(id: 3).sellableNow, isTrue);
    });

    test('table parsing + kitchen status label', () {
      final t = RestoTable.fromJson({
        'id': 3,
        'number': 'A3',
        'capacity': 6,
        'status': 'occupied',
      });
      expect(t.displayName, 'Meja A3');
      expect(t.status, TableStatus.occupied);
      expect(KitchenStatus.label('cooking'), 'Dimasak');
      expect(RestoOrderType.fromValue('takeaway'), RestoOrderType.takeaway);
    });
  });
}
