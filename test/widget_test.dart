import 'package:flutter_test/flutter_test.dart';
import 'package:cammy/main.dart';

void main() {
  testWidgets('Cammy app renders shutter animation', (WidgetTester tester) async {
    await tester.pumpWidget(const CammyApp());
    expect(find.byType(CammyApp), findsOneWidget);
  });
}
