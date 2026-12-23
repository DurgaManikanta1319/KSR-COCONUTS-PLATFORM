import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ksr_admin/main.dart';

void main() {
  testWidgets('KsrAdminApp renders login screen when unauthenticated', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const KsrAdminApp());
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('KSR Coconuts Admin'), findsOneWidget);
    expect(find.text('Sign In to Admin'), findsOneWidget);
  });
}
