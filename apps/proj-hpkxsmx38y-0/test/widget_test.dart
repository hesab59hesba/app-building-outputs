import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:buildai/main.dart';

void main() {
  testWidgets('BuildAI smoke test shows home shell', (tester) async {
    await tester.pumpWidget(const BuildAIApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('ابدأ تطبيقك'), findsOneWidget);
  });
}
