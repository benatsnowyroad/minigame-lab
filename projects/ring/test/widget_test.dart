import 'package:flutter_test/flutter_test.dart';
import 'package:ring/main.dart';

void main() {
  testWidgets('Ring app loads', (WidgetTester tester) async {
    await tester.pumpWidget(const RingApp());
    expect(find.text('Level 1'), findsOneWidget);
  });
}
