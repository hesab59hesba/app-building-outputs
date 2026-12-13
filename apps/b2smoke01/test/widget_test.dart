import 'package:flutter_test/flutter_test.dart';

import 'package:load_test_b2smoke01/main.dart';

void main() {
  testWidgets('app builds and shows the notes list',
      (WidgetTester tester) async {
    await tester.pumpWidget(const LoadTestB2smoke01App());

    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('No notes yet'), findsOneWidget);
    expect(find.text('New note'), findsOneWidget);
  });
}
