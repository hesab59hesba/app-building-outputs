import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_app/main.dart';

void main() {
  testWidgets('renders the home screen with app title and tabs',
      (tester) async {
    await tester.pumpWidget(const AlMotammarinApp());

    expect(find.text('المتمرن المنزلي'), findsOneWidget);
    expect(find.text('الرئيسية'), findsOneWidget);
    expect(find.text('الخطط'), findsOneWidget);
    expect(find.text('التقدم'), findsOneWidget);
  });
}
