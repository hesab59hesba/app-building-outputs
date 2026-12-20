import 'package:flutter_test/flutter_test.dart';
import 'package:load_38_1/main.dart';

void main() {
  testWidgets('renders the daily checklist and updates progress', (
    tester,
  ) async {
    await tester.pumpWidget(const LoadApp());
    await tester.pumpAndSettle();

    expect(find.text('Daily progress'), findsOneWidget);
    expect(find.text('2 of 4 done'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);

    await tester.tap(find.text('Drink water'));
    await tester.pumpAndSettle();

    expect(find.text('1 of 4 done'), findsOneWidget);
  });
}
