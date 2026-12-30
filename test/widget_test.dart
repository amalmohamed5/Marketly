import 'package:flutter_test/flutter_test.dart';
import 'package:marketly/main.dart';

void main() {
  testWidgets('MarketlyApp renders correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const MarketlyApp());
    expect(find.byType(MarketlyApp), findsOneWidget);
  });
}
