import 'package:flutter_test/flutter_test.dart';
import 'package:ksrcoconuts/main.dart';

void main() {
  testWidgets('KSR Coconuts app boots smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const KsrCoconutsApp(skipSplash: true));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('KSR Coconuts'), findsWidgets);
  });
}
