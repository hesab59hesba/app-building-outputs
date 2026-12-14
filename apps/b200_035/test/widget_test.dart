import 'package:bound_b200_035/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('workout log home screen renders', (WidgetTester tester) async {
    await tester.pumpWidget(const WorkoutApp());

    expect(find.text('Workout Log'), findsOneWidget);
    expect(find.text('No exercises yet'), findsOneWidget);
    expect(find.text('Add first exercise'), findsOneWidget);
  });
}
