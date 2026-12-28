import 'package:flutter/material.dart';

/// **MunDown Studio Design System**
///
/// Industrial-editorial studio language engineered from Stitch `DESIGN.md`:
/// - **Dark Obsidian** (`#0C0D10`) and **Light Studio Paper** (`#F6F6F3`)
/// - Tonal surface stepping (`surfaceLow` -> `surface` -> `surfaceHigh`)
///   with razor-sharp 1px hairline borders (`outlineVariant`)
/// - Three-role typography: `WixMadeforDisplay`, `InstrumentSans`, `RedHatMono`
/// - Single signature kinetic accent: **Electric Vermilion** (`#FF4D26`)
class AppTheme {
  AppTheme._();

  // ── Font Families (bundled offline in assets/fonts/) ──────
  static const String displayFont = 'WixMadeforDisplay';
  static const String bodyFont = 'InstrumentSans';
  static const String monoFont = 'RedHatMono';

  // ── Signature Brand & Semantic Palette ────────────────────
  static const Color vermilion = Color(0xFFFF4D26);
  static const Color vermilionLightMode = Color(0xFFD93814);
  static const Color vermilionSoftDark = Color(0xFFFF8A70);

  // Dark Obsidian Surface Steps
  static const Color darkBg = Color(0xFF0C0D10);
  static const Color darkSurfaceLowest = Color(0xFF08090B);
  static const Color darkSurfaceLow = Color(0xFF121419);
  static const Color darkSurface = Color(0xFF181B22);
  static const Color darkSurfaceHigh = Color(0xFF20242D);
  static const Color darkSurfaceHighest = Color(0xFF2A2F3A);
  static const Color darkOnSurface = Color(0xFFF2F3F5);
  static const Color darkOnSurfaceVariant = Color(0xFF9CA3AF);
  static const Color darkOutline = Color(0xFF6B7280);
  static const Color darkOutlineVariant = Color(0xFF262A34);
  static const Color darkPrimaryContainer = Color(0xFF2B140E);

  // Light Studio Paper Surface Steps
  static const Color lightBg = Color(0xFFF6F6F3);
  static const Color lightSurfaceLowest = Color(0xFFFFFFFF);
  static const Color lightSurfaceLow = Color(0xFFF0F0EC);
  static const Color lightSurface = Color(0xFFE8E8E3);
  static const Color lightSurfaceHigh = Color(0xFFDFDFD9);
  static const Color lightSurfaceHighest = Color(0xFFD4D4CD);
  static const Color lightOnSurface = Color(0xFF121419);
  static const Color lightOnSurfaceVariant = Color(0xFF525866);
  static const Color lightOutline = Color(0xFF737987);
  static const Color lightOutlineVariant = Color(0xFFD4D4CD);
  static const Color lightPrimaryContainer = Color(0xFFFFEDE9);
  static const Color lightOnPrimaryContainer = Color(0xFF8C1900);

  // Semantic Tokens
  static const Color kSuccessGreen = Color(0xFF22C55E);
  static const Color kSuccessDark = Color(0xFF16803C);
  static const Color kWarningAmber = Color(0xFFF59E0B);
  static const Color kWarningDark = Color(0xFFB45309);
  static const Color kErrorRed = Color(0xFFEF4444);
  static const Color kErrorDark = Color(0xFFDC2626);
  static const Color kOnGradient = Colors.white;
  static const Color kPlayerBg = Color(0xFF08090B);

  // Platform Brand Accents (subtle dot/icon markers)
  static const Color kBrandYouTube = Color(0xFFFF2E4C);
  static const Color kBrandInstagram = Color(0xFFE1306C);
  static const Color kBrandSoundCloud = Color(0xFFFF5500);
  static const Color kBrandTikTok = Color(0xFF25F4EE);

  // Backward-compatible aliases (mapped to the new unified identity)
  static const Color neonCyan = vermilion;
  static const Color neonPurple = vermilion;
  static const Color kNeonCyan = vermilion;
  static const Color kNeonPurple = vermilion;
  static const Color kDeepBg = darkBg;
  static const Color kSurface = darkSurface;
  static const Color kElevatedSurface = darkSurfaceHigh;
  static const Color kTextDim = darkOnSurfaceVariant;
  static const Color kGlassWhite = Color(0x14FFFFFF);

  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [vermilion, Color(0xFFFF6A3D)],
  );

  // ── Theme-Aware Color Helpers ─────────────────────────────
  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color primary(BuildContext context) =>
      isDark(context) ? vermilion : vermilionLightMode;

  static Color onPrimary(BuildContext context) =>
      isDark(context) ? darkBg : Colors.white;

  static Color primaryContainer(BuildContext context) =>
      isDark(context) ? darkPrimaryContainer : lightPrimaryContainer;

  static Color onPrimaryContainer(BuildContext context) =>
      isDark(context) ? vermilionSoftDark : lightOnPrimaryContainer;

  static Color background(BuildContext context) =>
      Theme.of(context).scaffoldBackgroundColor;

  static Color surfaceLowest(BuildContext context) =>
      isDark(context) ? darkSurfaceLowest : lightSurfaceLowest;

  static Color surfaceLow(BuildContext context) =>
      isDark(context) ? darkSurfaceLow : lightSurfaceLowest;

  static Color surface(BuildContext context) =>
      isDark(context) ? darkSurface : lightSurfaceLowest;

  static Color surfaceHigh(BuildContext context) =>
      isDark(context) ? darkSurfaceHigh : lightSurfaceLow;

  static Color surfaceHighest(BuildContext context) =>
      isDark(context) ? darkSurfaceHighest : lightSurface;

  static Color elevatedSurface(BuildContext context) => surfaceHigh(context);

  static Color onSurface(BuildContext context) =>
      isDark(context) ? darkOnSurface : lightOnSurface;

  static Color dimText(BuildContext context) =>
      isDark(context) ? darkOnSurfaceVariant : lightOnSurfaceVariant;

  static Color mutedText(BuildContext context) =>
      isDark(context) ? darkOutline : lightOutline;

  static Color hairline(BuildContext context) =>
      isDark(context) ? darkOutlineVariant : lightOutlineVariant;

  static Color glass(BuildContext context) => surfaceLow(context);

  static Color glassTint(BuildContext context) => surfaceHigh(context);

  static Color glassBorder(BuildContext context) => hairline(context);

  static Color divider(BuildContext context) => hairline(context);

  static Color disabled(BuildContext context) =>
      onSurface(context).withAlpha(88);

  static Color success(BuildContext context) =>
      isDark(context) ? kSuccessGreen : kSuccessDark;

  static Color warning(BuildContext context) =>
      isDark(context) ? kWarningAmber : kWarningDark;

  static Color error(BuildContext context) =>
      isDark(context) ? kErrorRed : kErrorDark;

  static Color accentCyan(BuildContext context) => primary(context);

  static Color accentPurple(BuildContext context) => primary(context);

  static List<BoxShadow> dockShadow(BuildContext context) => [
        BoxShadow(
          color: isDark(context)
              ? Colors.black.withAlpha(140)
              : const Color(0xFF121419).withAlpha(28),
          blurRadius: 32,
          offset: const Offset(0, 12),
        ),
      ];

  static List<BoxShadow> cardShadow(
    BuildContext context, {
    Color? accentGlow,
    double glowAlpha = 0.0,
  }) {
    if (isDark(context)) return const [];
    return [
      BoxShadow(
        color: const Color(0xFF121419).withAlpha(12),
        blurRadius: 12,
        offset: const Offset(0, 4),
      ),
    ];
  }

  static List<BoxShadow> neonGlow(Color color, {double intensity = 1.0}) => [
        BoxShadow(
          color: color.withAlpha((55 * intensity).clamp(0, 255).round()),
          blurRadius: 18 * intensity,
          offset: const Offset(0, 6),
        ),
      ];

  // ── Typography Helpers ────────────────────────────────────
  static TextStyle displayStyle(
    BuildContext context, {
    double size = 28,
    FontWeight weight = FontWeight.w700,
    Color? color,
    double letterSpacing = -0.75,
    double height = 1.12,
  }) =>
      TextStyle(
        fontFamily: displayFont,
        fontSize: size,
        fontWeight: weight,
        color: color ?? onSurface(context),
        letterSpacing: letterSpacing,
        height: height,
      );

  static TextStyle titleStyle(
    BuildContext context, {
    double size = 16,
    FontWeight weight = FontWeight.w600,
    Color? color,
    double letterSpacing = -0.15,
  }) =>
      TextStyle(
        fontFamily: bodyFont,
        fontSize: size,
        fontWeight: weight,
        color: color ?? onSurface(context),
        letterSpacing: letterSpacing,
      );

  static TextStyle bodyStyle(
    BuildContext context, {
    double size = 14,
    FontWeight weight = FontWeight.w400,
    Color? color,
    double height = 1.4,
  }) =>
      TextStyle(
        fontFamily: bodyFont,
        fontSize: size,
        fontWeight: weight,
        color: color ?? onSurface(context),
        height: height,
      );

  static TextStyle monoStyle(
    BuildContext context, {
    double size = 12,
    FontWeight weight = FontWeight.w500,
    Color? color,
    double letterSpacing = 0.3,
  }) =>
      TextStyle(
        fontFamily: monoFont,
        fontSize: size,
        fontWeight: weight,
        color: color ?? dimText(context),
        letterSpacing: letterSpacing,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  // ── Dark Obsidian Theme ───────────────────────────────────
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: bodyFont,
      colorScheme: const ColorScheme.dark(
        primary: vermilion,
        onPrimary: darkBg,
        primaryContainer: darkPrimaryContainer,
        onPrimaryContainer: vermilionSoftDark,
        secondary: Color(0xFFE2E4E9),
        onSecondary: darkBg,
        secondaryContainer: Color(0xFF242832),
        onSecondaryContainer: Color(0xFFE2E4E9),
        surface: darkSurface,
        onSurface: darkOnSurface,
        onSurfaceVariant: darkOnSurfaceVariant,
        outline: darkOutline,
        outlineVariant: darkOutlineVariant,
        error: kErrorRed,
        onError: Colors.white,
      ),
      scaffoldBackgroundColor: darkBg,
      dividerColor: darkOutlineVariant,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: displayFont,
          color: darkOnSurface,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.35,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: vermilion,
          foregroundColor: darkBg,
          elevation: 0,
          textStyle: const TextStyle(
            fontFamily: bodyFont,
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkSurfaceLow,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: darkOutlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: darkOutlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: vermilion, width: 1.4),
        ),
        hintStyle: const TextStyle(color: darkOnSurfaceVariant),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: darkSurfaceHigh,
        behavior: SnackBarBehavior.floating,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: darkOutlineVariant),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: darkSurfaceLow,
        elevation: 16,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: darkOutlineVariant),
        ),
      ),
    );
  }

  // ── Light Studio Paper Theme ──────────────────────────────
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: bodyFont,
      colorScheme: const ColorScheme.light(
        primary: vermilionLightMode,
        onPrimary: Colors.white,
        primaryContainer: lightPrimaryContainer,
        onPrimaryContainer: lightOnPrimaryContainer,
        secondary: Color(0xFF181B22),
        onSecondary: Colors.white,
        secondaryContainer: Color(0xFFEAEAE6),
        onSecondaryContainer: Color(0xFF181B22),
        surface: lightSurfaceLowest,
        onSurface: lightOnSurface,
        onSurfaceVariant: lightOnSurfaceVariant,
        outline: lightOutline,
        outlineVariant: lightOutlineVariant,
        error: kErrorDark,
        onError: Colors.white,
      ),
      scaffoldBackgroundColor: lightBg,
      dividerColor: lightOutlineVariant,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: displayFont,
          color: lightOnSurface,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.35,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: vermilionLightMode,
          foregroundColor: Colors.white,
          elevation: 0,
          textStyle: const TextStyle(
            fontFamily: bodyFont,
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: lightSurfaceLowest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: lightOutlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: lightOutlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: vermilionLightMode, width: 1.5),
        ),
        hintStyle: const TextStyle(color: lightOnSurfaceVariant),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: lightOnSurface,
        behavior: SnackBarBehavior.floating,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: lightSurfaceLowest,
        elevation: 12,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: lightOutlineVariant),
        ),
      ),
    );
  }
}
