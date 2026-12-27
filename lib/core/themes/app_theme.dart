import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  // ── Core Brand & Semantic Palette ─────────────────────────
  static const Color neonCyan = Color(0xFF00E5DF);
  static const Color neonPurple = Color(0xFF7C5CFF);
  static const Color neonMagenta = Color(0xFFC850C0);

  // Backward-compatible aliases
  static const Color kNeonCyan = neonCyan;
  static const Color kNeonPurple = neonPurple;
  static const Color kDeepBg = Color(0xFF0B0C15);
  static const Color kSurface = Color(0xFF141625);
  static const Color kElevatedSurface = Color(0xFF1B1E32);
  static const Color kErrorRed = Color(0xFFFF5C72);
  static const Color kSuccessGreen = Color(0xFF2CE59B);
  static const Color kWarningAmber = Color(0xFFFFB020);
  static const Color kTextDim = Color(0xA6E6E9F5);
  static const Color kGlassWhite = Color(0x16FFFFFF);
  static const Color kOnGradient = Colors.white;
  static const Color kPlayerBg = Color(0xFF06070C);

  // Light-mode legible accents
  static const Color _lightCyanAccent = Color(0xFF009B96);
  static const Color _lightPurpleAccent = Color(0xFF6344E8);

  // Platform shortcut brand tokens
  static const Color kBrandYouTube = Color(0xFFFF3B5C);
  static const Color kBrandInstagram = Color(0xFFE1306C);
  static const Color kBrandSoundCloud = Color(0xFFFF6A00);
  static const Color kBrandTikTokCyan = Color(0xFF25F4EE);

  // Light palette internals
  static const Color _lightBg = Color(0xFFF2F4FA);
  static const Color _lightSurface = Color(0xFFFFFFFF);
  static const Color _lightElevated = Color(0xFFF7F8FD);
  static const Color _lightOnSurface = Color(0xFF121426);
  static const Color _darkOnSurface = Color(0xFFF1F3FA);

  // ── Gradients ─────────────────────────────────────────────
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [neonPurple, neonCyan],
  );

  static const LinearGradient vibrantGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [neonPurple, Color(0xFF4F8BFF), neonCyan],
  );

  // ── Theme-Aware Helpers ───────────────────────────────────
  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color background(BuildContext context) =>
      Theme.of(context).scaffoldBackgroundColor;

  static Color surface(BuildContext context) =>
      Theme.of(context).colorScheme.surface;

  static Color elevatedSurface(BuildContext context) =>
      isDark(context) ? kElevatedSurface : _lightElevated;

  static Color onSurface(BuildContext context) =>
      Theme.of(context).colorScheme.onSurface;

  static Color dimText(BuildContext context) => isDark(context)
      ? _darkOnSurface.withAlpha(155)
      : _lightOnSurface.withAlpha(145);

  static Color mutedText(BuildContext context) => isDark(context)
      ? _darkOnSurface.withAlpha(105)
      : _lightOnSurface.withAlpha(105);

  static Color glass(BuildContext context) => isDark(context)
      ? const Color(0xCC16192B)
      : const Color(0xE6FFFFFF);

  static Color glassTint(BuildContext context) => isDark(context)
      ? Colors.white.withAlpha(14)
      : _lightOnSurface.withAlpha(10);

  static Color glassBorder(BuildContext context) => isDark(context)
      ? Colors.white.withAlpha(24)
      : _lightOnSurface.withAlpha(20);

  static Color divider(BuildContext context) => isDark(context)
      ? Colors.white.withAlpha(18)
      : _lightOnSurface.withAlpha(18);

  static Color disabled(BuildContext context) =>
      onSurface(context).withAlpha(90);

  /// High-contrast cyan accent adapted for light & dark mode text/icons.
  static Color accentCyan(BuildContext context) =>
      isDark(context) ? neonCyan : _lightCyanAccent;

  /// High-contrast purple accent adapted for light & dark mode text/icons.
  static Color accentPurple(BuildContext context) =>
      isDark(context) ? neonPurple : _lightPurpleAccent;

  /// Soft elevation shadow tuned for Cyber Glass surfaces.
  static List<BoxShadow> cardShadow(
    BuildContext context, {
    Color? accentGlow,
    double glowAlpha = 0.14,
  }) {
    final dark = isDark(context);
    return [
      BoxShadow(
        color: dark
            ? Colors.black.withAlpha(90)
            : const Color(0xFF1A1F3C).withAlpha(18),
        blurRadius: dark ? 22 : 18,
        offset: const Offset(0, 8),
      ),
      if (accentGlow != null)
        BoxShadow(
          color: accentGlow.withAlpha((255 * (dark ? glowAlpha : glowAlpha * 0.65)).round()),
          blurRadius: 24,
          spreadRadius: -4,
          offset: const Offset(0, 6),
        ),
    ];
  }

  /// Luminous neon button/element glow.
  static List<BoxShadow> neonGlow(Color color, {double intensity = 1.0}) {
    return [
      BoxShadow(
        color: color.withAlpha((90 * intensity).clamp(0, 255).round()),
        blurRadius: 18 * intensity,
        spreadRadius: -2,
        offset: const Offset(0, 6),
      ),
    ];
  }

  // ── Dark Theme ────────────────────────────────────────────
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: neonPurple,
        secondary: neonCyan,
        tertiary: neonMagenta,
        surface: kSurface,
        error: kErrorRed,
        onPrimary: kOnGradient,
        onSecondary: kDeepBg,
        onSurface: _darkOnSurface,
      ),
      scaffoldBackgroundColor: kDeepBg,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: _darkOnSurface,
          fontSize: 19,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: neonPurple,
          foregroundColor: kOnGradient,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: kSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.white.withAlpha(20)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.white.withAlpha(20)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: neonCyan, width: 1.4),
        ),
        hintStyle: TextStyle(color: _darkOnSurface.withAlpha(115)),
      ),
      cardTheme: CardThemeData(
        color: kSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.white.withAlpha(20)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: kElevatedSurface,
        behavior: SnackBarBehavior.floating,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: neonCyan.withAlpha(55)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: kSurface,
        elevation: 12,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: Colors.white.withAlpha(24)),
        ),
      ),
    );
  }

  // ── Light Theme ───────────────────────────────────────────
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        primary: _lightPurpleAccent,
        secondary: _lightCyanAccent,
        tertiary: neonMagenta,
        surface: _lightSurface,
        error: kErrorRed,
        onPrimary: kOnGradient,
        onSecondary: kOnGradient,
        onSurface: _lightOnSurface,
      ),
      scaffoldBackgroundColor: _lightBg,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: _lightOnSurface,
          fontSize: 19,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: _lightPurpleAccent,
          foregroundColor: kOnGradient,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _lightSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: _lightOnSurface.withAlpha(22)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: _lightOnSurface.withAlpha(22)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: _lightCyanAccent, width: 1.5),
        ),
        hintStyle: TextStyle(color: _lightOnSurface.withAlpha(115)),
      ),
      cardTheme: CardThemeData(
        color: _lightSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: _lightOnSurface.withAlpha(18)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: _lightSurface,
        behavior: SnackBarBehavior.floating,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: _lightCyanAccent.withAlpha(70)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: _lightSurface,
        elevation: 10,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: _lightOnSurface.withAlpha(18)),
        ),
      ),
    );
  }
}
