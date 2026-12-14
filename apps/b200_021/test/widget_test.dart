import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_021/main.dart';

void main() {
  testWidgets('renders the notes home screen with an add button',
      (WidgetTester tester) async {
    await tester.pumpWidget(const NotesApp());

    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('No notes yet'), findsOneWidget);
    expect(find.text('Add note'), findsOneWidget);
  });
}
