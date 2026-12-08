import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';

import 'package:pos_resto/l10n/lang_provider.dart';
import 'package:pos_resto/providers/auth_provider.dart';
import 'package:pos_resto/screens/reports/finance_screen.dart';
import 'package:pos_resto/services/api_service.dart';

Map<String, dynamic> _intelligence() => {
  'start_date': '2026-12-01',
  'end_date': '2026-12-31',
  'summary': {
    'net_sales': 10000000,
    'cogs': 3500000,
    'gross_profit': 6500000,
    'opex_total': 4000000,
    'operating_profit': 2500000,
    'tax_total': 1000000,
    'service_total': 500000,
    'tip_total': 200000,
    'cash_net': 3000000,
  },
  'bep': {
    'bep_rupiah': 8000000,
    'revenue': 10000000,
    'progress': 125.0,
    'achieved': true,
    'shortage': 0,
    'sold_units': 400,
    'bep_units': 320,
    'fixed_total': 4000000,
    'variable_total': 3500000,
    'cm_ratio': 50.0,
  },
  'simulation': {
    'rows': [
      {'level': 25, 'sales': 2000000, 'profit': -3000000},
      {'level': 100, 'sales': 8000000, 'profit': 0},
      {'level': 125, 'sales': 10000000, 'profit': 1000000},
    ],
  },
  'daily_target': {
    'mtd_revenue': 5000000,
    'pace_per_day': 500000,
    'required_per_day': 300000,
    'projected_eom': 15000000,
    'eta_date': '2026-12-20',
  },
  'health': {
    'status': 'UNTUNG',
    'alerts': [
      {'level': 'warning', 'message': 'HPP melebihi 40% pendapatan'},
    ],
  },
};

Widget _wrap(Widget child) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => LangProvider()),
      ChangeNotifierProvider(create: (_) => AuthProvider()),
    ],
    child: MaterialApp(home: child),
  );
}

void main() {
  tearDown(() {
    ApiService.client = http.Client();
  });

  testWidgets('finansial menampilkan P&L + BEP + simulasi dari server',
      (tester) async {
    ApiService.client = MockClient((request) async {
      expect(request.url.path, endsWith('/reports/intelligence'));
      expect(request.url.queryParameters['preset'], 'month');
      return http.Response(
        jsonEncode({'data': _intelligence()}),
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    await tester.pumpWidget(_wrap(const FinanceScreen(outletId: 1)));
    await tester.pumpAndSettle();

    expect(find.text('UNTUNG'), findsOneWidget);
    expect(find.textContaining('Rp10.000.000'), findsWidgets);
    expect(find.text('Target BEP tercapai (125.0%).'), findsOneWidget);
    expect(find.textContaining('HPP melebihi 40%'), findsOneWidget);
  });

  testWidgets('finansial menampilkan error + retry saat 403', (tester) async {
    ApiService.client = MockClient((request) async {
      return http.Response(
        jsonEncode({'message': 'Akses ditolak.'}),
        403,
        headers: {'content-type': 'application/json'},
      );
    });

    await tester.pumpWidget(_wrap(const FinanceScreen(outletId: 1)));
    await tester.pumpAndSettle();

    expect(find.text('Akses ditolak.'), findsOneWidget);
  });
}
