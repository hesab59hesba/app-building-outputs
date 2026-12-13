import 'package:flutter_test/flutter_test.dart';

import 'package:load_test_b2load20/main.dart';

void main() {
  testWidgets('renders the packing checklist with categories', (tester) async {
    await tester.pumpWidget(const PackingApp());

    expect(find.text('Packing Checklist'), findsOneWidget);
    expect(find.text('Documents'), findsOneWidget);
    expect(find.text('Clothing'), findsOneWidget);
  });
}
