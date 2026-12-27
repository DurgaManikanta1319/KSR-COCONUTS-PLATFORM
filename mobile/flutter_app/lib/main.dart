import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/biometric_lock_screen.dart';
import 'screens/main_shell.dart';
import 'screens/onboarding_screen.dart';
import 'screens/phone_login_screen.dart';
import 'screens/splash_screen.dart';
import 'services/notification_service.dart';
import 'services/permission_service.dart';
import 'services/sound_service.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';
import 'widgets/shared_widgets.dart';

class _KsrSmoothScrollBehavior extends MaterialScrollBehavior {
  const _KsrSmoothScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const BouncingScrollPhysics(
      decelerationRate: ScrollDecelerationRate.fast,
      parent: AlwaysScrollableScrollPhysics(),
    );
  }
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  } catch (_) {
    // Ignore when Firebase is not configured
  }
  runApp(const KsrCoconutsApp());
}

class KsrCoconutsApp extends StatefulWidget {
  final bool skipSplash;

  const KsrCoconutsApp({super.key, this.skipSplash = false});

  @override
  State<KsrCoconutsApp> createState() => _KsrCoconutsAppState();
}

class _KsrCoconutsAppState extends State<KsrCoconutsApp>
    with WidgetsBindingObserver {
  final AppState _appState = AppState();
  late bool _showSplash = !widget.skipSplash;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (!widget.skipSplash) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(PermissionService.requestAllStartupPermissions());
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_appState.checkInactivityTimeout());
      unawaited(_appState.syncIfStale());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      state: _appState,
      child: AnimatedBuilder(
        animation: _appState,
        builder: (context, _) {
          final seasonal = _appState.siteData.settings.resolveSeasonalTheme(DateTime.now());
          final isDark = _appState.isDark;
          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              systemNavigationBarColor: Colors.transparent,
              statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
              systemNavigationBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
            ),
            child: MaterialApp(
            title: 'KSR Coconuts',
            debugShowCheckedModeBanner: false,
            scrollBehavior: const _KsrSmoothScrollBehavior(),
            theme: AppTheme.light(seasonal: seasonal),
            darkTheme: AppTheme.dark(seasonal: seasonal),
            themeMode: _appState.isDark ? ThemeMode.dark : ThemeMode.light,
            builder: (context, child) => Listener(
              behavior: HitTestBehavior.translucent,
              onPointerDown: (_) => unawaited(SoundService.tap()),
              child: child ?? const SizedBox.shrink(),
            ),
            home: AnimatedSwitcher(
              duration: const Duration(milliseconds: 500),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, anim) {
                return FadeTransition(
                  opacity: anim,
                  child: ScaleTransition(
                    scale: Tween<double>(begin: 0.97, end: 1.0).animate(anim),
                    child: child,
                  ),
                );
              },
              child: _showSplash
                  ? SplashScreen(
                      key: const ValueKey('splash'),
                      onFinished: () {
                        if (mounted) setState(() => _showSplash = false);
                      },
                    )
                  : (!widget.skipSplash && !_appState.hasSeenOnboarding)
                      ? OnboardingScreen(
                          key: const ValueKey('onboarding'),
                          onComplete: () => _appState.completeOnboarding(),
                        )
                      : (!widget.skipSplash && !_appState.isLoggedIn)
                          ? PhoneLoginScreen(
                              key: const ValueKey('login'),
                              onVerified: () {},
                            )
                          : (!widget.skipSplash && _appState.needsBiometricUnlock)
                              ? const BiometricLockScreen(
                                  key: ValueKey('biometric_lock'),
                                )
                              : MainShell(
                                  key: const ValueKey('main'),
                                  showAgencyPopup: !widget.skipSplash,
                                ),
            ),
          ),
          );
        },
      ),
    );
  }
}
