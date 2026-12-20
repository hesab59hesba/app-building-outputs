import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_app/main.dart';

void main() {
  testWidgets('shows live matches, upcoming matches and navigation', (
    tester,
  ) async {
    await tester.pumpWidget(const SportsApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('مباشر الآن'), findsOneWidget);
    expect(find.text('الأهلي'), findsOneWidget);
    expect(find.text('القادمة'), findsOneWidget);
    expect(find.text('المفضلة'), findsOneWidget);
  });
}
