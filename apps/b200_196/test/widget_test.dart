import 'package:flutter_test/flutter_test.dart';
import 'package:bound_b200_196/main.dart';

void main() {
  testWidgets('shows the notes home screen', (tester) async {
    await tester.pumpWidget(const NotesApp());

    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('Add note'), findsOneWidget);
    expect(find.text('No notes yet'), findsOneWidget);
  });
}
