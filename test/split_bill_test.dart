import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pos_resto/providers/order_provider.dart';
import 'package:pos_resto/services/api_service.dart';

Map<String, dynamic> _childOrder() => {
  'id': 99,
  'order_number': 'ORD-99',
  'outlet_id': 1,
  'subtotal': 30000,
  'discount_amount': 0,
  'tax_amount': 0,
  'total_amount': 30000,
  'payment_status': 'paid',
  'order_status': 'completed',
  'created_at': '2026-12-08T10:00:00',
};

void main() {
  tearDown(() {
    ApiService.client = http.Client();
  });

  group('OrderProvider.splitBill', () {
    test('mengirim moves + payments ke endpoint split', () async {
      Map<String, dynamic>? sent;
      ApiService.client = MockClient((request) async {
        expect(request.url.path, endsWith('/orders/7/split'));
        sent = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(
          jsonEncode({'data': _childOrder()}),
          201,
          headers: {'content-type': 'application/json'},
        );
      });

      final provider = OrderProvider();
      final child = await provider.splitBill(
        7,
        [
          {'order_item_id': 11, 'quantity': 1},
        ],
        payments: [
          {'payment_method_id': 1, 'amount': 30000},
        ],
      );

      expect(child, isNotNull);
      expect(child!.orderNumber, 'ORD-99');
      expect((sent!['moves'] as List).single['order_item_id'], 11);
      expect((sent!['payments'] as List).single['payment_method_id'], 1);
    });

    test('gagal split mengisi error dan return null', () async {
      ApiService.client = MockClient((request) async {
        return http.Response(
          jsonEncode({'message': 'Item tidak valid.'}),
          422,
          headers: {'content-type': 'application/json'},
        );
      });

      final provider = OrderProvider();
      final child = await provider.splitBill(7, [
        {'order_item_id': 11, 'quantity': 99},
      ]);
      expect(child, isNull);
      expect(provider.error, isNotNull);
    });
  });
}
