import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_app/main.dart';

void main() {
  testWidgets('renders the hydration home screen', (tester) async {
    await tester.pumpWidget(const WaterCounterApp());
    await tester.pumpAndSettle();

    expect(find.text('عدّاد الماء 💧'), findsOneWidget);
    expect(find.text('ماء'), findsWidgets);
    expect(find.byType(NavigationBar), findsOneWidget);

    // Unmount so periodic timers are disposed cleanly.
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
