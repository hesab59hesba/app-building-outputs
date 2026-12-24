import 'package:flutter/material.dart';
import 'package:flutter_app/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('records an expense, persists it and shows monthly averages',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1080, 2070);
    tester.view.devicePixelRatio = 3.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(const ExpensesApp());
    await tester.pumpAndSettle();

    expect(find.text('مصاريفي'), findsOneWidget);
    expect(find.text('إضافة مصروف'), findsOneWidget);
    expect(find.text('لا توجد مصروفات هذا الشهر'), findsOneWidget);

    await tester.tap(find.text('إضافة مصروف'));
    await tester.pumpAndSettle();
    expect(find.text('مصروف جديد'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '25.5');
    await tester.tap(find.text('مواصلات'));
    await tester.pumpAndSettle();

    final saveButton = find.text('حفظ المصروف');
    await tester.ensureVisible(saveButton);
    await tester.pumpAndSettle();
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(find.text('تم حفظ المصروف'), findsOneWidget);
    expect(find.text('25.50 ر.س'), findsWidgets);
    expect(find.text('مواصلات'), findsOneWidget);
    expect(find.text('لا توجد مصروفات هذا الشهر'), findsNothing);

    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(const ExpensesApp());
    await tester.pumpAndSettle();
    expect(find.text('25.50 ر.س'), findsWidgets);
    expect(find.text('مواصلات'), findsOneWidget);

    await tester.tap(find.text('الملخص'));
    await tester.pumpAndSettle();
    expect(find.text('المتوسط اليومي'), findsOneWidget);
    expect(find.text('متوسط ٦ أشهر'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('حسب التصنيف'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('حسب التصنيف'), findsOneWidget);
    expect(find.textContaining('من الإجمالي'), findsOneWidget);
  });
}
