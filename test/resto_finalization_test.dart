import 'package:flutter_test/flutter_test.dart';
import 'package:pos_resto/models/resto.dart';
import 'package:pos_resto/providers/cart_provider.dart';
import 'package:pos_resto/models/product.dart';
import 'package:pos_resto/utils/menu_access.dart';

Product _menu({required int id}) {
  return Product(id: id, name: 'Menu $id', sellingPrice: 25000, currentStock: 10);
}

void main() {
  group('FINALIZATION v3.00 — retail hide + backend compat', () {
    test('modifier mengirim modifier_option_id (kontrak backend)', () {
      final m = ItemModifier(id: 7, name: '+Keju', price: 5000);
      final json = m.toJson();
      expect(json['modifier_id'], 7);
      expect(json['modifier_option_id'], 7);
      expect(json['quantity'], 1);
    });

    test('cart payload modifier membawa alias option id', () {
      final cart = CartProvider();
      cart.addItem(
        _menu(id: 1),
        modifiers: [ItemModifier(id: 3, name: 'Extra', price: 2000)],
      );
      final payload = cart.toOrderPayload();
      final mods =
          ((payload['items'] as List).first as Map)['modifiers'] as List;
      expect((mods.first as Map)['modifier_option_id'], 3);
    });

    test('waiter/dapur tidak boleh lihat menu manajerial/gudang', () {
      expect(menuVisibleForRole('waiter', stockRoles), isFalse);
      expect(menuVisibleForRole('waiter', reportRoles), isFalse);
      expect(menuVisibleForRole('dapur', stockRoles), isFalse);
      expect(menuVisibleForRole('dapur', salesRoles), isFalse);
      expect(menuVisibleForRole('waiter', restoServiceRoles), isTrue);
      expect(menuVisibleForRole('dapur', kitchenRoles), isTrue);
    });

    test('payload resto tetap nullable untuk backend lama', () {
      final cart = CartProvider();
      cart.addItem(_menu(id: 9));
      final payload = cart.toOrderPayload();
      expect(payload['order_type'], 'dine_in');
      expect(payload.containsKey('table_id'), isTrue);
      expect(payload.containsKey('waiter_name'), isTrue);
    });
  });
}
