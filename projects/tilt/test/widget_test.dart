import 'package:flutter_test/flutter_test.dart';
import 'package:tilt/main.dart';

void main() {
  testWidgets('Tilt app loads', (WidgetTester tester) async {
    await tester.pumpWidget(const TiltApp());
    expect(find.text('Level 1'), findsOneWidget);
  });
}
