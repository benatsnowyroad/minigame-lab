import 'package:flutter_test/flutter_test.dart';
import 'package:reflex/main.dart';

void main() {
  testWidgets('ReflexApp loads', (WidgetTester tester) async {
    await tester.pumpWidget(const ReflexApp());
    expect(find.text('TAP TO START'), findsOneWidget);
    expect(find.text('SCORE: 0'), findsOneWidget);
  });
}
