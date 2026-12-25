import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ksrcoconuts/main.dart';
import 'package:ksrcoconuts/screens/biometric_lock_screen.dart';
import 'package:ksrcoconuts/screens/home_screen.dart';
import 'package:ksrcoconuts/screens/phone_login_screen.dart';
import 'package:ksrcoconuts/screens/splash_screen.dart';
import 'package:ksrcoconuts/services/biometric_service.dart';
import 'package:ksrcoconuts/services/sound_service.dart';
import 'package:ksrcoconuts/state/app_state.dart';
import 'package:ksrcoconuts/widgets/otp_guard_sheet.dart';
import 'package:ksrcoconuts/widgets/shared_widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

void _mockSmsChannel({required bool succeed}) {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
    const MethodChannel('com.ksrcoconuts.app/sms'),
    (call) async => succeed,
  );
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
    const MethodChannel('plugins.flutter.io/url_launcher'),
    (call) async => false,
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    SoundService.enabled = false;
  });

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

  testWidgets('PhoneLoginScreen: successful SIM OTP login & OTP never shown outside inputs',
      (WidgetTester tester) async {
    _mockSmsChannel(succeed: true);
    final appState = AppState();
    var verifiedCalled = false;

    await tester.pumpWidget(
      AppStateScope(
        state: appState,
        child: MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: PhoneLoginScreen(
              otpGenerator: () => '4829',
              onVerified: () => verifiedCalled = true,
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Send OTP'), findsOneWidget);
    expect(find.text('Direct Call'), findsNothing);

    await tester.enterText(find.byType(TextField).at(0), 'Ram');
    await tester.enterText(find.byType(TextField).at(1), '9618667957');
    await tester.ensureVisible(find.text('Send OTP'));
    await tester.tap(find.text('Send OTP'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Enter verification code'), findsOneWidget);
    expect(find.textContaining('Resend OTP'), findsOneWidget);
    expect(find.text('Change number'), findsOneWidget);
    // OTP must never be displayed in any banner or text
    expect(find.textContaining('4829'), findsNothing);

    // Enter the 4 digits into the 4 OTP boxes
    await tester.enterText(find.byType(TextField).at(0), '4');
    await tester.enterText(find.byType(TextField).at(1), '8');
    await tester.enterText(find.byType(TextField).at(2), '2');
    await tester.enterText(find.byType(TextField).at(3), '9');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Login successful'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1600));
    expect(appState.isLoggedIn, isTrue);
    expect(verifiedCalled, isTrue);

    await tester.pumpWidget(const SizedBox());
    appState.dispose();
  });

  testWidgets('PhoneLoginScreen: incorrect OTP shows error and Resend OTP issues new code',
      (WidgetTester tester) async {
    _mockSmsChannel(succeed: true);
    final appState = AppState();
    var code = '1111';

    await tester.pumpWidget(
      AppStateScope(
        state: appState,
        child: MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: PhoneLoginScreen(
              resendCooldown: Duration.zero,
              otpGenerator: () => code,
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));

    await tester.enterText(find.byType(TextField).at(0), 'Ram');
    await tester.enterText(find.byType(TextField).at(1), '9618667957');
    await tester.ensureVisible(find.text('Send OTP'));
    await tester.tap(find.text('Send OTP'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Wrong OTP
    await tester.enterText(find.byType(TextField).at(0), '9');
    await tester.enterText(find.byType(TextField).at(1), '9');
    await tester.enterText(find.byType(TextField).at(2), '9');
    await tester.enterText(find.byType(TextField).at(3), '9');
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.textContaining('Incorrect verification code'), findsOneWidget);
    expect(appState.isLoggedIn, isFalse);

    // Resend OTP
    code = '2468';
    await tester.ensureVisible(find.text('Resend OTP'));
    await tester.tap(find.text('Resend OTP'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('Incorrect verification code'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    appState.dispose();
  });

  testWidgets('PhoneLoginScreen: expired OTP is rejected', (WidgetTester tester) async {
    _mockSmsChannel(succeed: true);
    final appState = AppState();

    await tester.pumpWidget(
      AppStateScope(
        state: appState,
        child: MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: PhoneLoginScreen(
              otpGenerator: () => '1234',
              otpTtl: const Duration(milliseconds: 50),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));

    await tester.enterText(find.byType(TextField).at(0), 'Ram');
    await tester.enterText(find.byType(TextField).at(1), '9618667957');
    await tester.ensureVisible(find.text('Send OTP'));
    await tester.tap(find.text('Send OTP'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Wait past expiry
    await tester.pump(const Duration(milliseconds: 100));

    await tester.enterText(find.byType(TextField).at(0), '1');
    await tester.enterText(find.byType(TextField).at(1), '2');
    await tester.enterText(find.byType(TextField).at(2), '3');
    await tester.enterText(find.byType(TextField).at(3), '4');
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.textContaining('expired'), findsOneWidget);
    expect(appState.isLoggedIn, isFalse);

    await tester.pumpWidget(const SizedBox());
    appState.dispose();
  });

  testWidgets('PhoneLoginScreen: SIM/network failure keeps user on phone step',
      (WidgetTester tester) async {
    _mockSmsChannel(succeed: false);
    final appState = AppState();

    await tester.pumpWidget(
      AppStateScope(
        state: appState,
        child: const MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: PhoneLoginScreen(),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));

    await tester.enterText(find.byType(TextField).at(0), 'Ram');
    await tester.enterText(find.byType(TextField).at(1), '9618667957');
    await tester.ensureVisible(find.text('Send OTP'));
    await tester.tap(find.text('Send OTP'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Enter verification code'), findsNothing);
    expect(find.textContaining('Could not send SIM verification SMS'), findsOneWidget);
    expect(find.text('Send OTP'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    appState.dispose();
  });

  testWidgets('HomeScreen: canceled logout keeps session, confirmed sign out clears session',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1290, 2796);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Future<void> pumpFrames([int count = 10]) async {
      for (var i = 0; i < count; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    SharedPreferences.setMockInitialValues({
      'ksr_logged_in': true,
      'ksr_cust_name': 'Ram',
      'ksr_cust_phone': '+919618667957',
    });
    final appState = AppState();

    await tester.pumpWidget(
      AppStateScope(
        state: appState,
        child: MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(
              disableAnimations: true,
              textScaler: TextScaler.linear(0.55),
            ),
            child: Scaffold(
              body: HomeScreen(onSelectCategory: (_) {}),
            ),
          ),
        ),
      ),
    );
    await pumpFrames(12);

    // Open Logout slide-up sheet from dropdown menu and tap Cancel
    await tester.tap(find.byIcon(Icons.more_vert_rounded));
    await pumpFrames();
    await tester.tap(find.byIcon(Icons.logout_rounded));
    await pumpFrames();
    expect(find.text('Logout?'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await pumpFrames();
    expect(appState.isLoggedIn, isTrue);

    // Open Logout slide-up sheet from dropdown menu and tap Logout
    await tester.tap(find.byIcon(Icons.more_vert_rounded));
    await pumpFrames();
    await tester.tap(find.byIcon(Icons.logout_rounded));
    await pumpFrames();
    await tester.tap(find.text('Logout'));
    await pumpFrames();
    expect(appState.isLoggedIn, isFalse);

    await tester.pumpWidget(const SizedBox());
    appState.dispose();
  });

  testWidgets('PhoneLoginScreen: strict phone validation, 3-attempt lockout, and Emergency Login',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1290, 2796);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    _mockSmsChannel(succeed: true);
    final appState = AppState();

    await tester.pumpWidget(
      AppStateScope(
        state: appState,
        child: MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: PhoneLoginScreen(
              otpGenerator: () => '4829',
              emergencyCode: '998915',
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));

    // Rejects invalid Indian mobile starting with 1
    await tester.enterText(find.byType(TextField).at(0), 'Ram');
    await tester.enterText(find.byType(TextField).at(1), '1234567890');
    await tester.ensureVisible(find.text('Send OTP'));
    await tester.tap(find.text('Send OTP'));
    await tester.pump();
    expect(find.textContaining('valid 10-digit Indian mobile'), findsOneWidget);

    // Valid number sends OTP
    await tester.enterText(find.byType(TextField).at(1), '9618667957');
    await tester.tap(find.text('Send OTP'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // 3 wrong attempts lock out the OTP
    for (var attempt = 0; attempt < 3; attempt++) {
      await tester.enterText(find.byType(TextField).at(0), '0');
      await tester.enterText(find.byType(TextField).at(1), '0');
      await tester.enterText(find.byType(TextField).at(2), '0');
      await tester.enterText(find.byType(TextField).at(3), '${attempt + 1}');
      await tester.pump(const Duration(milliseconds: 500));
    }
    expect(find.textContaining('Too many wrong attempts'), findsOneWidget);

    // Switch back and use Emergency Login
    await tester.ensureVisible(find.text('Change number'));
    await tester.tap(find.text('Change number'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    await tester.ensureVisible(find.text('Emergency Login'));
    await tester.tap(find.text('Emergency Login'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.enterText(find.byType(TextField).at(2), '998915');
    await tester.ensureVisible(find.text('Verify Emergency Access'));
    await tester.pump();
    await tester.tap(find.text('Verify Emergency Access'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1600));

    expect(appState.isLoggedIn, isTrue);
    expect(appState.isOtpVerified, isFalse);

    await tester.pumpWidget(const SizedBox());
    appState.dispose();
  });

  testWidgets('AppState: stays logged in under 48h and auto-logouts after 48h inactivity',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final appState = AppState();
    await tester.pump(const Duration(milliseconds: 100));

    await appState.loginWithPhone(name: 'Ram', phone: '+919618667957');
    final activeBase = appState.lastActiveAt!;

    // 47 hours inactive -> still logged in
    final expiredEarly = await appState.checkInactivityTimeout(
      now: activeBase.add(const Duration(hours: 47)),
    );
    expect(expiredEarly, isFalse);
    expect(appState.isLoggedIn, isTrue);

    // 49 hours inactive -> auto-logged out
    final expiredLate = await appState.checkInactivityTimeout(
      now: appState.lastActiveAt!.add(const Duration(hours: 49)),
    );
    expect(expiredLate, isTrue);
    expect(appState.isLoggedIn, isFalse);

    appState.dispose();
  });

  testWidgets('BiometricLockScreen: unlocks session on biometric/screen lock success',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      'ksr_logged_in': true,
      'ksr_cust_name': 'Ram',
      'ksr_cust_phone': '+919618667957',
      'ksr_biometric_enabled': true,
    });
    BiometricService.testCanAuthenticate = () async => true;
    BiometricService.testAuthenticate = ({required title, required subtitle}) async => true;
    addTearDown(() {
      BiometricService.testCanAuthenticate = null;
      BiometricService.testAuthenticate = null;
    });

    final appState = AppState();
    await tester.pumpWidget(
      AppStateScope(
        state: appState,
        child: const MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: BiometricLockScreen(),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(appState.isLoggedIn, isTrue);
    expect(appState.needsBiometricUnlock, isFalse);

    await tester.pumpWidget(const SizedBox());
    appState.dispose();
  });

  testWidgets('OTP Guard: UPI payment requires strict SIM OTP verification',
      (WidgetTester tester) async {
    _mockSmsChannel(succeed: true);
    SharedPreferences.setMockInitialValues({
      'ksr_logged_in': true,
      'ksr_otp_verified': false,
      'ksr_cust_name': 'Ram',
      'ksr_cust_phone': '+919618667957',
    });
    final appState = AppState();
    bool? result;

    await tester.pumpWidget(
      AppStateScope(
        state: appState,
        child: MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: Builder(
              builder: (ctx) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () async {
                      result = await ensureOtpVerifiedForAction(
                        ctx,
                        actionTitle: 'Verify SIM OTP for UPI Payment',
                        alwaysRequireOtp: true,
                        otpGenerator: () => '7351',
                      );
                    },
                    child: const Text('Open UPI'),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    await tester.tap(find.text('Open UPI'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Verify SIM OTP for UPI Payment'), findsOneWidget);

    await tester.tap(find.text('Send SIM OTP'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Enter OTP 7351 into the 4 OTP fields (index 1..4 since index 0 is phone)
    await tester.enterText(find.byType(TextField).at(1), '7');
    await tester.enterText(find.byType(TextField).at(2), '3');
    await tester.enterText(find.byType(TextField).at(3), '5');
    await tester.enterText(find.byType(TextField).at(4), '1');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(result, isTrue);
    expect(appState.isOtpVerified, isTrue);

    await tester.pumpWidget(const SizedBox());
    appState.dispose();
  });
}
