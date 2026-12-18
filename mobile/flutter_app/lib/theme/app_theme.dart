import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/site_models.dart';

class AppColors {
  // Light: Warm Tropical Boutique
  static const lightBg = Color(0xFFFAF7F2);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightSurfaceAlt = Color(0xFFF2ECE2);
  static const lightPrimary = Color(0xFF143D2B); // Deep Palm Forest
  static const lightAccent = Color(0xFFC86D3B); // Terracotta Coconut Husk
  static const lightFresh = Color(0xFF2D8A56); // Tender Green
  static const lightText = Color(0xFF1B241E);
  static const lightTextMuted = Color(0xFF6B736C);
  static const lightBorder = Color(0xFFE6DDD0);

  // Dark: Deep Jungle Espresso
  static const darkBg = Color(0xFF101613);
  static const darkSurface = Color(0xFF19221D);
  static const darkSurfaceAlt = Color(0xFF222E27);
  static const darkPrimary = Color(0xFF5CC98B); // Crisp Sage
  static const darkAccent = Color(0xFFE5A952); // Warm Amber Gold
  static const darkFresh = Color(0xFF42B877);
  static const darkText = Color(0xFFF3F5F2);
  static const darkTextMuted = Color(0xFF9AA79F);
  static const darkBorder = Color(0xFF2B3830);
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

class AppTheme {
  static ThemeData light({SeasonalTheme seasonal = SeasonalTheme.standard}) {
    final p = _SeasonalPalette.lightFor(seasonal);
    final base = ThemeData.light(useMaterial3: true);
    final textTheme = GoogleFonts.plusJakartaSansTextTheme(base.textTheme).copyWith(
      displayLarge: GoogleFonts.fraunces(
        fontSize: 30,
        fontWeight: FontWeight.w700,
        color: AppColors.lightText,
        letterSpacing: -0.5,
      ),
      headlineMedium: GoogleFonts.fraunces(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: AppColors.lightText,
      ),
      titleLarge: GoogleFonts.fraunces(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: AppColors.lightText,
      ),
    );

    return base.copyWith(
      scaffoldBackgroundColor: p.bg,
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
      textTheme: textTheme,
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
    final textTheme = GoogleFonts.plusJakartaSansTextTheme(base.textTheme).copyWith(
      displayLarge: GoogleFonts.fraunces(
        fontSize: 30,
        fontWeight: FontWeight.w700,
        color: AppColors.darkText,
        letterSpacing: -0.5,
      ),
      headlineMedium: GoogleFonts.fraunces(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: AppColors.darkText,
      ),
      titleLarge: GoogleFonts.fraunces(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: AppColors.darkText,
      ),
    );

    return base.copyWith(
      scaffoldBackgroundColor: p.bg,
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
      textTheme: textTheme,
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
