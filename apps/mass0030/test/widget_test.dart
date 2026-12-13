import 'package:flutter_test/flutter_test.dart';

import 'package:mass_mass0030/main.dart';

void main() {
  testWidgets('app builds and shows the workout log', (tester) async {
    await tester.pumpWidget(const MassApp());

    expect(find.text('Mass mass0030'), findsOneWidget);
    expect(find.text('No exercises yet'), findsOneWidget);
  });
}
