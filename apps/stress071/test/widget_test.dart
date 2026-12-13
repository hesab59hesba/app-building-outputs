import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress071/main.dart';

void main() {
  testWidgets('notes app smoke test: shows list and can add a note',
      (tester) async {
    await tester.pumpWidget(const NotesApp());

    // Core list screen renders with an empty state.
    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('No notes yet'), findsOneWidget);

    // Add a note through the add note screen.
    await tester.tap(find.byKey(const Key('add_note_fab')));
    await tester.pumpAndSettle();

    await tester.enterText(
        find.byKey(const Key('title_field')), 'Groceries');
    await tester.enterText(
        find.byKey(const Key('body_field')), 'Milk, eggs, bread');
    await tester.tap(find.byKey(const Key('save_note_button')));
    await tester.pumpAndSettle();

    // The new note appears in the list.
    expect(find.text('Groceries'), findsOneWidget);
    expect(find.text('Milk, eggs, bread'), findsOneWidget);
  });
}
