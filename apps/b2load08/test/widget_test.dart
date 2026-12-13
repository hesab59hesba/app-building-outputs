import 'package:flutter_test/flutter_test.dart';

import 'package:load_test_b2load08/calendar.dart';
import 'package:load_test_b2load08/main.dart';
import 'package:load_test_b2load08/mood_store.dart';

void main() {
  testWidgets('smoke test: app bar and calendar render', (tester) async {
    await tester.pumpWidget(MoodJournalApp(store: MoodStore()));

    expect(find.text('Mood Journal'), findsOneWidget);
    expect(find.byType(CalendarGrid), findsOneWidget);
    expect(find.text('M'), findsOneWidget);
  });
}
