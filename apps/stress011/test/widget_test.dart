import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_stress011/main.dart';

void main() {
  testWidgets('renders the notes list screen', (tester) async {
    await tester.pumpWidget(const NotesApp());

    expect(find.text('Stress stress011'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(find.text('No notes yet'), findsOneWidget);
  });
}
