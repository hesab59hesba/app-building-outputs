import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress004/main.dart';

void main() {
  testWidgets('smoke test: app builds and shows the recipe list', (tester) async {
    await tester.pumpWidget(const StressStress004App());
    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text('Garlic Butter Pasta'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });
}
