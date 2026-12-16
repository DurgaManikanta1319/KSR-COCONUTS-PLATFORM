import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ksrcoconuts/main.dart';
import 'package:ksrcoconuts/screens/splash_screen.dart';

void main() {
  testWidgets('KSR Coconuts app boots smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const KsrCoconutsApp(skipSplash: true));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('KSR Coconuts'), findsWidgets);
  });

  testWidgets('SplashScreen plays cleanly and finishes', (WidgetTester tester) async {
    var finished = false;
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: SplashScreen(onFinished: () => finished = true),
        ),
      ),
    );

    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.text('Skip'), findsNothing);

    await tester.pump(const Duration(seconds: 8));
    expect(finished, isTrue);
  });
}
