import 'package:feature_drop/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('demo dashboard renders with animated sections',
      (WidgetTester tester) async {
    await tester.pumpWidget(const FeatureDropDemoApp());
    await tester.pumpAndSettle();

    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('CardStack'), findsOneWidget);
    expect(find.text('Story'), findsOneWidget);
    expect(find.text('Editorial'), findsOneWidget);
    expect(find.text('Instant Checkout'), findsOneWidget);
    expect(find.text('See Feature Drop'), findsOneWidget);
  });
}
