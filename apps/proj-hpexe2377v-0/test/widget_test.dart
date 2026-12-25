import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_app/main.dart';

void main() {
  testWidgets('library, reader and settings render at large text scale', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(412, 915));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(const ReaderApp());
    await tester.pumpAndSettle();

    expect(find.text('قارئي المريح'), findsWidgets);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('تنفّس بهدوء'), findsOneWidget);

    final nav = find.byType(NavigationBar);
    await tester.tap(
      find.descendant(of: nav, matching: find.text('القارئ')),
    );
    await tester.pumpAndSettle();
    expect(find.text('التالي'), findsOneWidget);

    await tester.tap(
      find.descendant(of: nav, matching: find.text('الإعدادات')),
    );
    await tester.pumpAndSettle();
    expect(find.text('سمة التطبيق'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
