import 'package:flutter_test/flutter_test.dart';
import 'package:fold/main.dart';

void main() {
  testWidgets('Fold app loads', (WidgetTester tester) async {
    await tester.pumpWidget(const FoldApp());
    expect(find.text('Level 1'), findsOneWidget);
  });
}
