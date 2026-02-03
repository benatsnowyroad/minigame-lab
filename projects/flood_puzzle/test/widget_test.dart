import 'package:flutter_test/flutter_test.dart';
import 'package:flood_puzzle/main.dart';

void main() {
  testWidgets('App launches without error', (WidgetTester tester) async {
    await tester.pumpWidget(const FloodPuzzleApp());
    expect(find.text('FLOOD'), findsOneWidget);
  });
}
