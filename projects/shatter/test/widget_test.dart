import 'package:flutter_test/flutter_test.dart';
import 'package:shatter/main.dart';

void main() {
  testWidgets('Shatter app loads', (WidgetTester tester) async {
    await tester.pumpWidget(const ShatterApp());
    expect(find.text('Level 1'), findsOneWidget);
  });
}
