import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pos_resto/main.dart';

void main() {
  testWidgets('Splash screen renders POS Resto branding', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.byType(Image), findsOneWidget);

    expect(find.text('POSResto'), findsOneWidget);

    expect(find.text('Mudah • Cepat • Terpercaya'), findsOneWidget);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}

