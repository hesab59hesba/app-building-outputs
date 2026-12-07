import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_app/data_store.dart';
import 'package:flutter_app/main.dart';

void main() {
  testWidgets('renders the feed with seeded content', (tester) async {
    await tester.pumpWidget(TawasolApp(store: InMemoryDataStore()));
    await tester.pumpAndSettle();

    // App bar title of the home shell.
    expect(find.text('تواصل'), findsOneWidget);
    // One of the seeded posts is visible in the feed.
    expect(find.textContaining('غروب اليوم'), findsOneWidget);
  });
}
