import 'package:flutter_test/flutter_test.dart';
import 'package:pos_resto/models/product.dart';
import 'package:pos_resto/models/resto.dart';
import 'package:pos_resto/providers/cart_provider.dart';

Map<String, dynamic> _menuJson() => {
  'id': 10,
  'name': 'Ayam Goreng',
  'selling_price': 20000,
  'current_stock': 10,
  'modifiers': [
    {
      'id': 1,
      'name': 'Level Pedas',
      'required': true,
      'max_select': 1,
      'selection_type': 'single',
      'options': [
        {'id': 11, 'name': 'Tidak Pedas', 'price_delta': 0},
        {'id': 12, 'name': 'Level 3', 'price_delta': 2000},
      ],
    },
    {
      'id': 2,
      'name': 'Topping',
      'required': false,
      'max_select': 2,
      'selection_type': 'multiple',
      'options': [
        {'id': 21, 'name': '+Keju', 'price_delta': 5000},
        {'id': 22, 'name': '+Telur', 'price_delta': 4000},
        {'id': 23, 'name': '+Nasi', 'price_delta': 3000},
      ],
    },
  ],
};

void main() {
  group('Modifier resmi backend', () {
    test('parse grup + opsi dari /resto/menu', () {
      final p = Product.fromJson(_menuJson());
      expect(p.hasModifiers, isTrue);
      expect(p.modifierGroups.length, 2);
      final level = p.modifierGroups.first;
      expect(level.required, isTrue);
      expect(level.singleChoice, isTrue);
      expect(level.minSelect, 1);
      expect(level.options.first.id, 11);
      expect(level.options[1].priceDelta, 2000);
    });

    test('tanpa key modifiers = tanpa modifier (kompatibel /products)', () {
      final p = Product.fromJson({
        'id': 1,
        'name': 'Teh',
        'selling_price': 5000,
        'current_stock': 5,
      });
      expect(p.hasModifiers, isFalse);
    });

    test('grup tanpa opsi diabaikan', () {
      final p = Product.fromJson({
        'id': 2,
        'name': 'X',
        'selling_price': 1000,
        'current_stock': 1,
        'modifiers': [
          {'id': 9, 'name': 'Kosong', 'options': []},
        ],
      });
      expect(p.hasModifiers, isFalse);
    });

    test('setItemModifiers mengganti modifier satu baris', () {
      final p = Product.fromJson(_menuJson());
      final cart = CartProvider();
      cart.addItem(p);
      cart.setItemModifiers(0, [
        ItemModifier(id: 21, name: '+Keju', price: 5000),
      ]);
      expect(cart.items.single.modifiers.single.id, 21);
      expect(cart.items.single.unitPrice, 25000);
      // baris lain tidak ikut berubah
      cart.addItem(p);
      cart.setItemModifiers(1, [
        ItemModifier(id: 22, name: '+Telur', price: 4000),
      ]);
      expect(cart.items[0].modifiers.single.id, 21);
      expect(cart.items[1].modifiers.single.id, 22);
    });

    test('payload checkout memakai modifier_option_id resmi', () {
      final p = Product.fromJson(_menuJson());
      final cart = CartProvider();
      cart.addItem(
        p,
        modifiers: const [
          // dibangun dari opsi resmi (id = modifier_option_id)
        ],
      );
      // Simulasi pilihan Level 3 + Keju via model ItemModifier.
      cart.removeItem(0);
      cart.addItem(
        p,
        modifiers: [
          ItemModifier(id: 12, name: 'Level 3', price: 2000),
          ItemModifier(id: 21, name: '+Keju', price: 5000),
        ],
      );
      expect(cart.items.single.unitPrice, 27000);
      final payload = cart.toOrderPayload();
      final mods =
          ((payload['items'] as List).first as Map)['modifiers'] as List;
      expect(mods.length, 2);
      expect((mods.first as Map)['modifier_option_id'], 12);
      expect((mods.last as Map)['modifier_option_id'], 21);
    });
  });
}
