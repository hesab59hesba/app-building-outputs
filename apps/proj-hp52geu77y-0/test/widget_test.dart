import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_app/app.dart';
import 'package:flutter_app/widgets/featured_card.dart';

void main() {
  testWidgets('shows the discover feed with its main actions', (tester) async {
    await tester.pumpWidget(const AkwadApp());
    await tester.pumpAndSettle();

    expect(find.text('أكواد ومشاركات'), findsOneWidget);
    expect(find.text('مختارات اليوم'), findsOneWidget);
    expect(find.byType(FeaturedCard), findsOneWidget);
    expect(find.text('أول عنصر آمن في أي قائمة'), findsOneWidget);
    expect(find.text('شارك'), findsOneWidget);
  });
}
