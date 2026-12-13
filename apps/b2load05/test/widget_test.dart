import 'package:flutter_test/flutter_test.dart';

import 'package:load_test_b2load05/main.dart';

void main() {
  testWidgets('renders the reading list with seeded books', (tester) async {
    await tester.pumpWidget(const LoadTestB2load05App());

    expect(find.text('My Reading List'), findsOneWidget);
    expect(find.text('The Hobbit'), findsOneWidget);
    expect(find.text('J.R.R. Tolkien'), findsOneWidget);
    expect(find.byTooltip('Add a book'), findsOneWidget);
  });
}
