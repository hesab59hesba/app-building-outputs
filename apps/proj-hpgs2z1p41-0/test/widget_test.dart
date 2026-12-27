import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_app/main.dart';

void main() {
  testWidgets('تعرض الرئيسية ملخص الصندوق وتبويبات التنقل',
      (WidgetTester tester) async {
    await tester.pumpWidget(const SandouqiApp());
    await tester.pumpAndSettle();

    expect(find.text('صندوقي'), findsWidgets);
    expect(find.text('إجمالي المصروفات'), findsOneWidget);
    expect(find.text('2,920.00 ر.س'), findsOneWidget);
    expect(find.text('إضافة مصروف جديد'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
