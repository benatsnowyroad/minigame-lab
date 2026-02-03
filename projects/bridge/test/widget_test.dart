import 'package:flutter_test/flutter_test.dart';
import 'package:bridge/main.dart';

void main() {
  testWidgets('Bridge app loads', (WidgetTester tester) async {
    await tester.pumpWidget(const BridgeApp());
    expect(find.text('Level 1'), findsOneWidget);
  });
}
