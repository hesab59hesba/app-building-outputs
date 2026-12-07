import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tip_splitter_two/main.dart';

void main() {
  testWidgets('renders the calculator and splits bill, tip, and total',
      (tester) async {
    await tester.pumpWidget(const TipSplitterApp());

    expect(find.text('Tip Splitter'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.byType(Slider), findsOneWidget);
    expect(find.byType(ChoiceChip), findsNWidgets(4));

    await tester.enterText(find.byType(TextField), '100');
    await tester.pump();

    expect(find.text('\$15.00'), findsOneWidget);
    expect(find.text('\$115.00'), findsOneWidget);
    expect(find.text('\$57.50'), findsOneWidget);
  });
}
