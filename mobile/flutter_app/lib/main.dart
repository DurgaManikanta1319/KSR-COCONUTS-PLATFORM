import 'package:flutter/material.dart';
import 'screens/main_shell.dart';
import 'screens/onboarding_screen.dart';
import 'screens/splash_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';
import 'widgets/shared_widgets.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const KsrCoconutsApp());
}

class KsrCoconutsApp extends StatefulWidget {
  final bool skipSplash;

  const KsrCoconutsApp({super.key, this.skipSplash = false});

  @override
  State<KsrCoconutsApp> createState() => _KsrCoconutsAppState();
}

class _KsrCoconutsAppState extends State<KsrCoconutsApp> {
  final AppState _appState = AppState();
  late bool _showSplash = !widget.skipSplash;

  @override
  void dispose() {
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
          return MaterialApp(
            title: 'KSR Coconuts',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(seasonal: seasonal),
            darkTheme: AppTheme.dark(seasonal: seasonal),
            themeMode: _appState.isDark ? ThemeMode.dark : ThemeMode.light,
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
                      : MainShell(
                          key: const ValueKey('main'),
                          showAgencyPopup: !widget.skipSplash,
                        ),
            ),
          );
        },
      ),
    );
  }
}
