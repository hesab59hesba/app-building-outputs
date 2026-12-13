import 'package:flutter_test/flutter_test.dart';

import 'package:load_test_b2load12/main.dart';

void main() {
  testWidgets('nap timer renders idle state with start and stop buttons',
      (tester) async {
    await tester.pumpWidget(const LoadTestB2load12App());

    expect(find.text('20:00'), findsOneWidget);
    expect(find.text('Start'), findsOneWidget);
    expect(find.text('Stop'), findsOneWidget);
  });
}
