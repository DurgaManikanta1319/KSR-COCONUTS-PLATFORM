import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../state/admin_state.dart';

class AdminColors {
  static const bg = Color(0xFF07110B);
  static const sidebar = Color(0xFF0B1911);
  static const card = Color(0xFF0C1B12);
  static const cardElevated = Color(0xFF102418);
  static const inputBg = Color(0xFF050C08);
  static const emerald = Color(0xFF10B981);
  static const emeraldLight = Color(0xFF34D399);
  static const emeraldSoft = Color(0x2610B981);
  static const border = Color(0x2610B981);
  static const subtleBorder = Color(0x14FFFFFF);
  static const textPrimary = Color(0xFFF5F5F5);
  static const textSecondary = Color(0xFFA3A3A3);
  static const textMuted = Color(0xFF737373);
  static const danger = Color(0xFFEF4444);
  static const warning = Color(0xFFF59E0B);
  static const info = Color(0xFF38BDF8);
}

class AdminPalette {
  final Brightness brightness;
  final Color bg;
  final Color surface;
  final Color card;
  final Color cardElevated;
  final Color inputBg;
  final Color primary;
  final Color primaryLight;
  final Color onPrimary;
  final Color border;
  final Color subtleBorder;
  final Color textPrimary;
  final Color textSecondary;

  const AdminPalette({
    required this.brightness,
    required this.bg,
    required this.surface,
    required this.card,
    required this.cardElevated,
    required this.inputBg,
    required this.primary,
    required this.primaryLight,
    required this.onPrimary,
    required this.border,
    required this.subtleBorder,
    required this.textPrimary,
    required this.textSecondary,
  });

  static AdminPalette of(AdminThemePreset preset) {
    switch (preset) {
      case AdminThemePreset.emeraldNoir:
        return const AdminPalette(
          brightness: Brightness.dark,
          bg: Color(0xFF06100A),
          surface: Color(0xFF0B1911),
          card: Color(0xFF0D1E14),
          cardElevated: Color(0xFF12281B),
          inputBg: Color(0xFF040B07),
          primary: Color(0xFF10B981),
          primaryLight: Color(0xFF34D399),
          onPrimary: Color(0xFF032217),
          border: Color(0x3310B981),
          subtleBorder: Color(0x18FFFFFF),
          textPrimary: Color(0xFFF5F7F6),
          textSecondary: Color(0xFFA3B3AA),
        );
      case AdminThemePreset.royalGold:
        return const AdminPalette(
          brightness: Brightness.dark,
          bg: Color(0xFF0B0906),
          surface: Color(0xFF14110B),
          card: Color(0xFF1A150D),
          cardElevated: Color(0xFF231C11),
          inputBg: Color(0xFF090704),
          primary: Color(0xFFF59E0B),
          primaryLight: Color(0xFFFBBF24),
          onPrimary: Color(0xFF241602),
          border: Color(0x38F59E0B),
          subtleBorder: Color(0x18FFFFFF),
          textPrimary: Color(0xFFFAF6EE),
          textSecondary: Color(0xFFBDB3A1),
        );
      case AdminThemePreset.midnightOcean:
        return const AdminPalette(
          brightness: Brightness.dark,
          bg: Color(0xFF060C16),
          surface: Color(0xFF0B1424),
          card: Color(0xFF0F1B30),
          cardElevated: Color(0xFF152540),
          inputBg: Color(0xFF040810),
          primary: Color(0xFF38BDF8),
          primaryLight: Color(0xFF7DD3FC),
          onPrimary: Color(0xFF041D2E),
          border: Color(0x3338BDF8),
          subtleBorder: Color(0x18FFFFFF),
          textPrimary: Color(0xFFF1F6FC),
          textSecondary: Color(0xFF9FB2C9),
        );
      case AdminThemePreset.cleanDaylight:
        return const AdminPalette(
          brightness: Brightness.light,
          bg: Color(0xFFF3F7F4),
          surface: Color(0xFFFFFFFF),
          card: Color(0xFFFFFFFF),
          cardElevated: Color(0xFFEAF2EC),
          inputBg: Color(0xFFF7FAF8),
          primary: Color(0xFF059669),
          primaryLight: Color(0xFF10B981),
          onPrimary: Color(0xFFFFFFFF),
          border: Color(0x33059669),
          subtleBorder: Color(0x18000000),
          textPrimary: Color(0xFF0F1E15),
          textSecondary: Color(0xFF52665A),
        );
    }
  }
}

class AdminTheme {
  static ThemeData dark([AdminThemePreset preset = AdminThemePreset.emeraldNoir]) {
    final p = AdminPalette.of(preset);
    final isLight = p.brightness == Brightness.light;
    final base = isLight ? ThemeData.light(useMaterial3: true) : ThemeData.dark(useMaterial3: true);
    final jakarta = GoogleFonts.plusJakartaSansTextTheme(base.textTheme).apply(
      bodyColor: p.textPrimary,
      displayColor: p.textPrimary,
    );
    TextStyle? bold(TextStyle? s) => GoogleFonts.plusJakartaSans(
          textStyle: s,
          fontWeight: FontWeight.w700,
          color: p.textPrimary,
        );
    final textTheme = jakarta.copyWith(
      displayLarge: bold(jakarta.displayLarge),
      displayMedium: bold(jakarta.displayMedium),
      displaySmall: bold(jakarta.displaySmall),
      headlineLarge: bold(jakarta.headlineLarge),
      headlineMedium: bold(jakarta.headlineMedium),
      headlineSmall: bold(jakarta.headlineSmall),
      titleLarge: bold(jakarta.titleLarge),
      titleMedium: bold(jakarta.titleMedium),
      titleSmall: bold(jakarta.titleSmall),
      bodyLarge: bold(jakarta.bodyLarge),
      bodyMedium: bold(jakarta.bodyMedium),
      bodySmall: bold(jakarta.bodySmall),
      labelLarge: bold(jakarta.labelLarge),
      labelMedium: bold(jakarta.labelMedium),
      labelSmall: bold(jakarta.labelSmall),
    );

    return base.copyWith(
      scaffoldBackgroundColor: p.bg,
      colorScheme: ColorScheme(
        brightness: p.brightness,
        primary: p.primary,
        onPrimary: p.onPrimary,
        secondary: p.primaryLight,
        onSecondary: p.onPrimary,
        error: AdminColors.danger,
        onError: Colors.white,
        surface: p.card,
        onSurface: p.textPrimary,
        outline: p.border,
        surfaceContainerHighest: p.cardElevated,
      ),
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: p.surface,
        foregroundColor: p.textPrimary,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w800,
          fontSize: 18,
          color: p.textPrimary,
        ),
      ),
      cardTheme: CardThemeData(
        color: p.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: p.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.inputBg,
        hintStyle: TextStyle(color: p.textSecondary.withValues(alpha: 0.7), fontSize: 13),
        labelStyle: TextStyle(color: p.textSecondary, fontSize: 13),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: p.subtleBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: p.subtleBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: p.primary, width: 1.6),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: p.primary,
          foregroundColor: p.onPrimary,
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.textPrimary,
          side: BorderSide(color: p.border),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: p.cardElevated,
        selectedColor: p.primary.withValues(alpha: 0.2),
        labelStyle: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.w600),
        side: BorderSide(color: p.subtleBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      dividerTheme: DividerThemeData(color: p.subtleBorder, thickness: 1),
      dialogTheme: DialogThemeData(
        backgroundColor: p.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: p.border),
        ),
      ),
    );
  }
}
