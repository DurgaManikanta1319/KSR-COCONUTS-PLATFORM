import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/site_models.dart';

class AppColors {
  // KSR Buddy Brand Tokens
  static const buddyGreen = Color(0xFF35C978);
  static const neonYellow = Color(0xFFDFFF00); // Dark mode electric lime-yellow
  static const softNeonYellow = Color(0xFFE8FF70); // Light mode soft neon yellow
  static const palmForest = Color(0xFF073B25);
  static const coconutCream = Color(0xFFF3F9E9);
  static const mintSurface = Color(0xFFD8EEDC);
  static const coconutBrown = Color(0xFFA65B42);
  static const aquaLive = Color(0xFF22D3EE);

  // Light Buddy Mode
  static const lightBg = coconutCream; // #F3F9E9
  static const lightSurface = mintSurface; // #D8EEDC
  static const lightSurfaceAlt = Color(0xFFE6F5E8);
  static const lightPrimary = buddyGreen; // #35C978
  static const lightAccent = coconutBrown; // #A65B42 (Prices & details)
  static const lightFresh = softNeonYellow; // #E8FF70 (Highlights)
  static const lightText = palmForest; // #073B25 (Text & icons)
  static const lightTextMuted = Color(0xFF2B5944);
  static const lightBorder = Color(0xFF9EDBB7);

  // Dark Buddy Mode
  static const darkBg = Color(0xFF042215); // Deep Palm Forest backdrop
  static const darkSurface = palmForest; // #073B25
  static const darkSurfaceAlt = Color(0xFF0C4D31);
  static const darkPrimary = buddyGreen; // #35C978
  static const darkAccent = neonYellow; // #DFFF00
  static const darkFresh = aquaLive;
  static const darkText = coconutCream; // #F3F9E9
  static const darkTextMuted = Color(0xFFA8D5BA);
  static const darkBorder = Color(0xFF1D6E48);
}

class _SeasonalPalette {
  final Color bg;
  final Color surface;
  final Color primary;
  final Color accent;
  final Color fresh;
  final Color border;

  const _SeasonalPalette({
    required this.bg,
    required this.surface,
    required this.primary,
    required this.accent,
    required this.fresh,
    required this.border,
  });

  static _SeasonalPalette lightFor(SeasonalTheme t) => switch (t) {
        SeasonalTheme.winter => const _SeasonalPalette(
            bg: Color(0xFFF2F7FB),
            surface: Color(0xFFFFFFFF),
            primary: Color(0xFF1B4965),
            accent: Color(0xFF3A86B8),
            fresh: Color(0xFF2D8A7B),
            border: Color(0xFFD6E6F2),
          ),
        SeasonalTheme.christmas => const _SeasonalPalette(
            bg: Color(0xFFFDFBF7),
            surface: Color(0xFFFFFFFF),
            primary: Color(0xFF14532D),
            accent: Color(0xFFDC2626),
            fresh: Color(0xFFD97706),
            border: Color(0xFFEBD9D9),
          ),
        SeasonalTheme.newYear => const _SeasonalPalette(
            bg: Color(0xFFF7F6FC),
            surface: Color(0xFFFFFFFF),
            primary: Color(0xFF1E1B4B),
            accent: Color(0xFFD97706),
            fresh: Color(0xFF4F46E5),
            border: Color(0xFFE2DFF2),
          ),
        SeasonalTheme.pongal => const _SeasonalPalette(
            bg: Color(0xFFFFFBF2),
            surface: Color(0xFFFFFFFF),
            primary: Color(0xFF15803D),
            accent: Color(0xFFD97706),
            fresh: Color(0xFFC2410C),
            border: Color(0xFFF0E0C2),
          ),
        SeasonalTheme.standard => const _SeasonalPalette(
            bg: AppColors.lightBg,
            surface: AppColors.lightSurface,
            primary: AppColors.lightPrimary,
            accent: AppColors.lightAccent,
            fresh: AppColors.lightFresh,
            border: AppColors.lightBorder,
          ),
      };

  static _SeasonalPalette darkFor(SeasonalTheme t) => switch (t) {
        SeasonalTheme.winter => const _SeasonalPalette(
            bg: Color(0xFF0A141E),
            surface: Color(0xFF122130),
            primary: Color(0xFF7CC6FE),
            accent: Color(0xFF5FA8D3),
            fresh: Color(0xFF4FD1C5),
            border: Color(0xFF20374D),
          ),
        SeasonalTheme.christmas => const _SeasonalPalette(
            bg: Color(0xFF0D1711),
            surface: Color(0xFF15241B),
            primary: Color(0xFF4ADE80),
            accent: Color(0xFFF87171),
            fresh: Color(0xFFFBBF24),
            border: Color(0xFF293B2F),
          ),
        SeasonalTheme.newYear => const _SeasonalPalette(
            bg: Color(0xFF090818),
            surface: Color(0xFF13112B),
            primary: Color(0xFFA5B4FC),
            accent: Color(0xFFFBBF24),
            fresh: Color(0xFF818CF8),
            border: Color(0xFF27244D),
          ),
        SeasonalTheme.pongal => const _SeasonalPalette(
            bg: Color(0xFF14110A),
            surface: Color(0xFF211C10),
            primary: Color(0xFF4ADE80),
            accent: Color(0xFFFBBF24),
            fresh: Color(0xFFFB923C),
            border: Color(0xFF3A301B),
          ),
        SeasonalTheme.standard => const _SeasonalPalette(
            bg: AppColors.darkBg,
            surface: AppColors.darkSurface,
            primary: AppColors.darkPrimary,
            accent: AppColors.darkAccent,
            fresh: AppColors.darkFresh,
            border: AppColors.darkBorder,
          ),
      };
}

class _KsrPageTransitionsBuilder extends PageTransitionsBuilder {
  const _KsrPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.04),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}

class AppTheme {
  static TextTheme _boldJakartaTextTheme(TextTheme base, Color textColor) {
    TextStyle? boldStyle(TextStyle? s, {double? fontSize, FontWeight weight = FontWeight.w700, double? letterSpacing}) {
      return GoogleFonts.plusJakartaSans(
        textStyle: s,
        fontSize: fontSize ?? s?.fontSize,
        fontWeight: weight,
        color: textColor,
        letterSpacing: letterSpacing ?? s?.letterSpacing,
      );
    }

    final jakarta = GoogleFonts.plusJakartaSansTextTheme(base);
    return jakarta.copyWith(
      displayLarge: boldStyle(jakarta.displayLarge, fontSize: 30, weight: FontWeight.w800, letterSpacing: -0.5),
      displayMedium: boldStyle(jakarta.displayMedium, weight: FontWeight.w800),
      displaySmall: boldStyle(jakarta.displaySmall, weight: FontWeight.w700),
      headlineLarge: boldStyle(jakarta.headlineLarge, weight: FontWeight.w800),
      headlineMedium: boldStyle(jakarta.headlineMedium, fontSize: 22, weight: FontWeight.w700),
      headlineSmall: boldStyle(jakarta.headlineSmall, weight: FontWeight.w700),
      titleLarge: boldStyle(jakarta.titleLarge, fontSize: 18, weight: FontWeight.w700),
      titleMedium: boldStyle(jakarta.titleMedium, weight: FontWeight.w700),
      titleSmall: boldStyle(jakarta.titleSmall, weight: FontWeight.w700),
      bodyLarge: boldStyle(jakarta.bodyLarge, weight: FontWeight.w700),
      bodyMedium: boldStyle(jakarta.bodyMedium, weight: FontWeight.w700),
      bodySmall: boldStyle(jakarta.bodySmall, weight: FontWeight.w700),
      labelLarge: boldStyle(jakarta.labelLarge, weight: FontWeight.w700),
      labelMedium: boldStyle(jakarta.labelMedium, weight: FontWeight.w700),
      labelSmall: boldStyle(jakarta.labelSmall, weight: FontWeight.w700),
    );
  }

  static ThemeData light({SeasonalTheme seasonal = SeasonalTheme.standard}) {
    final p = _SeasonalPalette.lightFor(seasonal);
    final base = ThemeData.light(useMaterial3: true);
    final textTheme = _boldJakartaTextTheme(base.textTheme, AppColors.lightText);

    return base.copyWith(
      scaffoldBackgroundColor: p.bg,
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
          TargetPlatform.iOS: _KsrPageTransitionsBuilder(),
          TargetPlatform.windows: _KsrPageTransitionsBuilder(),
        },
      ),
      colorScheme: ColorScheme.light(
        primary: p.primary,
        secondary: p.accent,
        tertiary: p.fresh,
        surface: p.surface,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: AppColors.lightText,
        outline: p.border,
      ),
      cardTheme: CardThemeData(
        color: p.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: p.border, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: p.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: p.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: p.primary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: p.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  static ThemeData dark({SeasonalTheme seasonal = SeasonalTheme.standard}) {
    final p = _SeasonalPalette.darkFor(seasonal);
    final base = ThemeData.dark(useMaterial3: true);
    final textTheme = _boldJakartaTextTheme(base.textTheme, AppColors.darkText);

    return base.copyWith(
      scaffoldBackgroundColor: p.bg,
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
          TargetPlatform.iOS: _KsrPageTransitionsBuilder(),
          TargetPlatform.windows: _KsrPageTransitionsBuilder(),
        },
      ),
      colorScheme: ColorScheme.dark(
        primary: p.primary,
        secondary: p.accent,
        tertiary: p.fresh,
        surface: p.surface,
        onPrimary: const Color(0xFF0B1912),
        onSecondary: const Color(0xFF1A1205),
        onSurface: AppColors.darkText,
        outline: p.border,
      ),
      cardTheme: CardThemeData(
        color: p.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: p.border, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkSurfaceAlt,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.darkPrimary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.darkPrimary,
          foregroundColor: const Color(0xFF0B1912),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
