import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_app/main.dart';

void main() {
  testWidgets('shows the daily digest and opens the hero story',
      (tester) async {
    await tester.pumpWidget(const MoujazApp());
    expect(find.text('الموجز'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 800));
    await tester.pumpAndSettle();

    expect(find.text('موجز'), findsWidgets);
    expect(find.text('موجزك اليوم'), findsOneWidget);
    expect(find.text('قصة اليوم'), findsOneWidget);

    final readButton = find.text('اقرأ القصة');
    await tester.ensureVisible(readButton);
    await tester.pumpAndSettle();
    await tester.tap(readButton);
    await tester.pumpAndSettle();

    expect(find.text('احفظ للقراءة لاحقًا'), findsOneWidget);
    expect(find.byIcon(Icons.format_size_rounded), findsWidgets);
  });
}
