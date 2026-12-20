import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_16_0/main.dart';

void main() {
  testWidgets('shows the daily checklist and navigation', (tester) async {
    await tester.pumpWidget(const LoadApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.byType(CheckboxListTile), findsWidgets);
  });
}
