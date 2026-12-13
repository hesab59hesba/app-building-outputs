import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress086/main.dart';

void main() {
  testWidgets('renders the notes list screen', (WidgetTester tester) async {
    await tester.pumpWidget(const NotesApp());

    expect(find.text('My Notes'), findsOneWidget);
    expect(find.byTooltip('Add note'), findsOneWidget);
    expect(find.text('Welcome'), findsOneWidget);
  });
}
