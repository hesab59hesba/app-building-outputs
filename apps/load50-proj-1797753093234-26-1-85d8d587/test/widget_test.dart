import 'package:flutter_test/flutter_test.dart';
import 'package:load_26_1/app.dart';
import 'package:load_26_1/state/habit_store.dart';

void main() {
  testWidgets('shows the daily checklist and checks off a habit', (
    tester,
  ) async {
    final store = HabitStore.seeded();
    await tester.pumpWidget(HabitApp(store: store));
    await tester.pumpAndSettle();

    expect(find.text('Today'), findsWidgets);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);

    final before = store.todayDone;
    await tester.tap(find.text('Drink water'));
    await tester.pumpAndSettle();

    expect(store.todayDone, before + 1);
    expect(find.textContaining('Done today'), findsWidgets);
  });
}
