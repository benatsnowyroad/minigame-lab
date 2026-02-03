import 'package:flutter_test/flutter_test.dart';
import 'package:push_puzzle/main.dart';

void main() {
  testWidgets('App launches', (WidgetTester tester) async {
    await tester.pumpWidget(const PushApp());
    expect(find.text('PUSH'), findsOneWidget);
  });
}
