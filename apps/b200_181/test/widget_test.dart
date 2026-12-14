import 'package:bound_b200_181/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the notes list and adds a note', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const NotesApp());

    expect(find.text('Bound b200_181'), findsOneWidget);
    expect(find.text('No notes yet'), findsOneWidget);

    await tester.tap(find.text('New note'));
    await tester.pumpAndSettle();

    expect(find.text('New note'), findsOneWidget);
    expect(find.text('Save note'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Weekend plans',
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Visit the farmers market and try a new recipe.',
    );
    await tester.tap(find.text('Save note'));
    await tester.pumpAndSettle();

    expect(find.text('Weekend plans'), findsOneWidget);
    expect(find.text('1 note'), findsOneWidget);
    expect(find.text('No notes yet'), findsNothing);
  });
}
