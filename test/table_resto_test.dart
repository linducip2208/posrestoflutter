import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pos_resto/models/resto.dart';
import 'package:pos_resto/providers/cart_provider.dart';
import 'package:pos_resto/providers/table_provider.dart';
import 'package:pos_resto/services/api_service.dart';
import 'package:pos_resto/models/product.dart';

void main() {
  tearDown(() {
    ApiService.client = http.Client();
  });

  group('TableProvider — kontrak /tables datar', () {
    test('fetch memetakan number/name/status/current_order_id', () async {
      ApiService.client = MockClient((request) async {
        expect(request.url.path, endsWith('/tables'));
        return http.Response(
          jsonEncode({
            'data': [
              {
                'id': 3,
                'number': 'A3',
                'name': 'A3',
                'capacity': 6,
                'status': 'occupied',
                'current_order_id': 42,
              },
              {'id': 4, 'number': '5', 'capacity': 4, 'status': 'dirty'},
            ],
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final provider = TableProvider();
      await provider.fetchTables(outletId: 1);

      expect(provider.error, isNull);
      expect(provider.tables.length, 2);
      expect(provider.tables.first.currentOrderId, 42);
      expect(provider.occupiedCount, 1);
      expect(provider.availableCount, 0);
      expect(provider.tables.last.status, TableStatus.dirty);
    });

    test('404 = backend lama: list kosong tanpa error fatal', () async {
      ApiService.client = MockClient((request) async {
        return http.Response('{"message":"Not found"}', 404,
            headers: {'content-type': 'application/json'});
      });

      final provider = TableProvider();
      await provider.fetchTables(outletId: 1);

      expect(provider.tables, isEmpty);
      expect(provider.error, isNull);
    });

    test('fetch memetakan session_id untuk pindah meja', () async {
      ApiService.client = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'data': [
              {
                'id': 5,
                'number': 'B1',
                'capacity': 4,
                'status': 'occupied',
                'current_order_id': 77,
                'session_id': 12,
              },
            ],
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final provider = TableProvider();
      await provider.fetchTables(outletId: 1);

      expect(provider.tables.single.sessionId, 12);
    });

    test('transferSession mengirim dining_table_id tujuan', () async {
      Map<String, dynamic>? sent;
      String? path;
      ApiService.client = MockClient((request) async {
        path = request.url.path;
        sent = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(
          jsonEncode({'data': {'id': 12, 'status': 'open'}}),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final provider = TableProvider();
      final ok = await provider.transferSession(12, 8);

      expect(ok, isTrue);
      expect(path, endsWith('/resto/sessions/12/transfer'));
      expect(sent!['dining_table_id'], 8);
    });

    test('updateStatus optimistis memperbarui state lokal', () async {
      var calls = 0;
      ApiService.client = MockClient((request) async {
        calls++;
        return http.Response('{"data":{"id":7,"status":"occupied"}}', 200,
            headers: {'content-type': 'application/json'});
      });

      final provider = TableProvider();
      final ok = await provider.updateStatus(7, TableStatus.occupied);

      expect(ok, isTrue);
      expect(calls, 1);
    });
  });

  group('Cart resto — payload open-bill & kitchen', () {
    test('payload membawa order_type/table/note/modifier alias', () {
      final cart = CartProvider()
        ..addItem(
          Product(id: 1, name: 'Nasi Goreng', sellingPrice: 25000, currentStock: 10),
          modifiers: [ItemModifier(id: 9, name: '+Telur', price: 5000)],
        )
        ..setTable(RestoTable(id: 3, number: 'A3', status: TableStatus.occupied))
        ..setOrderNote('Pedas sedang');

      final payload = cart.toOrderPayload();
      expect(payload['order_type'], 'dine_in');
      expect(payload['table_number'], 'A3');
      expect(payload['note'], 'Pedas sedang');
      final mods = ((payload['items'] as List).first as Map)['modifiers'] as List;
      expect((mods.first as Map)['modifier_option_id'], 9);
    });
  });
}
