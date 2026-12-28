import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// **MunDown — Apple Music × iOS 26 Liquid Glass Design System**
///
/// Built from our approved Apple Music × iOS 26 Liquid Glass visual showcase
/// and Stitch `DESIGN.md`:
/// - Rich Obsidian-Plum Dark Mode (`#0D0A0F` / `#16121A`) with lush ambient
///   crimson-plum diffusion behind glass & artwork
/// - Crisp iOS Daylight Light Mode (`#F5F5F7` / `#FFFFFF`) with silky frosted
///   translucent glass
/// - Signature Apple Music Rose-Crimson (`#FA2D48` / `#FF375F`)
/// - True SF Pro typography on iOS (clean geometric sans on Android/Desktop)
///   with bold 32px iOS Large Titles and smooth squircle geometry (`20–28px`)
class AppTheme {
  AppTheme._();

  // On iOS, null uses Apple's authentic SF Pro Display / SF Pro Text system font!
  // On non-iOS platforms, falls back cleanly to InstrumentSans.
  static String? get uiFont =>
      (!kIsWeb && Platform.isIOS) ? null : 'InstrumentSans';

  static String? get displayFont =>
      (!kIsWeb && Platform.isIOS) ? null : 'WixMadeforDisplay';

  // ── Signature Apple Music & iOS 26 Palette ────────────────
  static const Color roseCrimson = Color(0xFFFA2D48);
  static const Color roseCrimsonBright = Color(0xFFFF375F);
  static const Color roseCrimsonLightMode = Color(0xFFD61F3C);

  // Obsidian-Plum Dark Grounds
  static const Color darkBg = Color(0xFF0D0A0F);
  static const Color darkSurfaceLowest = Color(0xFF08060A);
  static const Color darkSurfaceLow = Color(0xFF16121A);
  static const Color darkSurface = Color(0xFF1F1A24);
  static const Color darkSurfaceHigh = Color(0xFF2A2332);
  static const Color darkSurfaceHighest = Color(0xFF362E40);
  static const Color darkOnSurface = Color(0xFFF5F5F7);
  static const Color darkOnSurfaceVariant = Color(0xFFB8AFC2);
  static const Color darkOutlineVariant = Color(0xFF362E40);
  static const Color darkPrimaryContainer = Color(0xFF4A0A18);

  // Luminous iOS Light Grounds
  static const Color lightBg = Color(0xFFF5F5F7);
  static const Color lightSurfaceLowest = Color(0xFFFFFFFF);
  static const Color lightSurfaceLow = Color(0xFFFFFFFF);
  static const Color lightSurface = Color(0xFFEFEFF4);
  static const Color lightSurfaceHigh = Color(0xFFE5E5EA);
  static const Color lightSurfaceHighest = Color(0xFFD1D1D6);
  static const Color lightOnSurface = Color(0xFF1C191F);
  static const Color lightOnSurfaceVariant = Color(0xFF635D6B);
  static const Color lightOutlineVariant = Color(0xFFD8D4DF);
  static const Color lightPrimaryContainer = Color(0xFFFFE5E9);

  // Platform Ambient Backlight Colors
  static const Color kBrandYouTube = Color(0xFFFF1E3C);
  static const Color kBrandTikTok = Color(0xFF25F4EE);
  static const Color kBrandInstagram = Color(0xFFE1306C);
  static const Color kBrandSoundCloud = Color(0xFFFF6A00);

  // Apple Settings Vivid Icon Badge Colors
  static const Color badgeCrimson = roseCrimson;
  static const Color badgeBlue = Color(0xFF0A84FF);
  static const Color badgeGreen = Color(0xFF30D158);
  static const Color badgeIndigo = Color(0xFF5E5CE6);
  static const Color badgeTeal = Color(0xFF30B0C7);
  static const Color badgeOrange = Color(0xFFFF9F0A);

  // Semantic Tokens
  static const Color kSuccessGreen = Color(0xFF30D158);
  static const Color kSuccessDark = Color(0xFF1E9E43);
  static const Color kWarningAmber = Color(0xFFFF9F0A);
  static const Color kWarningDark = Color(0xFFC97500);
  static const Color kErrorRed = Color(0xFFFF453A);
  static const Color kErrorDark = Color(0xFFD92D20);
  static const Color kOnGradient = Colors.white;
  static const Color kPlayerBg = Color(0xFF08060A);

  // Backward-compatible aliases (mapped cleanly to Rose-Crimson Liquid Glass)
  static const Color vermilion = roseCrimson;
  static const Color neonCyan = roseCrimson;
  static const Color neonPurple = roseCrimsonBright;
  static const Color kNeonCyan = roseCrimson;
  static const Color kNeonPurple = roseCrimsonBright;
  static const Color kDeepBg = darkBg;
  static const Color kSurface = darkSurface;
  static const Color kElevatedSurface = darkSurfaceHigh;
  static const Color kTextDim = darkOnSurfaceVariant;
  static const Color kGlassWhite = Color(0x18FFFFFF);

  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [roseCrimson, roseCrimsonBright],
  );

  // ── Theme-Aware Color Helpers ─────────────────────────────
  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color primary(BuildContext context) =>
      isDark(context) ? roseCrimson : roseCrimsonLightMode;

  static Color onPrimary(BuildContext context) => Colors.white;

  static Color primaryContainer(BuildContext context) =>
      isDark(context) ? darkPrimaryContainer : lightPrimaryContainer;

  static Color onPrimaryContainer(BuildContext context) =>
      isDark(context) ? const Color(0xFFFFD9DF) : const Color(0xFF680013);

  static Color background(BuildContext context) =>
      Theme.of(context).scaffoldBackgroundColor;

  static Color surfaceLowest(BuildContext context) =>
      isDark(context) ? darkSurfaceLowest : lightSurfaceLowest;

  static Color surfaceLow(BuildContext context) =>
      isDark(context) ? darkSurfaceLow : lightSurfaceLow;

  static Color surface(BuildContext context) =>
      isDark(context) ? darkSurface : lightSurfaceLowest;

  static Color surfaceHigh(BuildContext context) =>
      isDark(context) ? darkSurfaceHigh : lightSurface;

  static Color surfaceHighest(BuildContext context) =>
      isDark(context) ? darkSurfaceHighest : lightSurfaceHigh;

  static Color elevatedSurface(BuildContext context) => surfaceHigh(context);

  static Color onSurface(BuildContext context) =>
      isDark(context) ? darkOnSurface : lightOnSurface;

  static Color dimText(BuildContext context) =>
      isDark(context) ? darkOnSurfaceVariant : lightOnSurfaceVariant;

  static Color mutedText(BuildContext context) =>
      dimText(context).withAlpha(180);

  /// Liquid Glass translucent fill color.
  static Color liquidFill(BuildContext context, {double? opacity}) {
    if (isDark(context)) {
      final a = ((opacity ?? 0.62) * 255).round();
      return const Color(0xFF221C29).withAlpha(a);
    } else {
      final a = ((opacity ?? 0.78) * 255).round();
      return Colors.white.withAlpha(a);
    }
  }

  /// Crisp optical specular top/perimeter rim for Liquid Glass surfaces.
  static Color liquidRim(BuildContext context, {bool strong = false}) {
    if (isDark(context)) {
      return Colors.white.withAlpha(strong ? 58 : 30);
    }
    return Colors.white.withAlpha(strong ? 235 : 190);
  }

  static Color hairline(BuildContext context) => isDark(context)
      ? Colors.white.withAlpha(26)
      : const Color(0xFF1C191F).withAlpha(20);

  static Color glass(BuildContext context) => liquidFill(context);

  static Color glassTint(BuildContext context) => isDark(context)
      ? Colors.white.withAlpha(18)
      : const Color(0xFF1C191F).withAlpha(12);

  static Color glassBorder(BuildContext context) => hairline(context);

  static Color divider(BuildContext context) => hairline(context);

  static Color disabled(BuildContext context) =>
      onSurface(context).withAlpha(90);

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
              ? Colors.black.withAlpha(155)
              : const Color(0xFF1C191F).withAlpha(32),
          blurRadius: 34,
          offset: const Offset(0, 14),
        ),
        if (isDark(context))
          BoxShadow(
            color: roseCrimson.withAlpha(22),
            blurRadius: 28,
            offset: const Offset(0, 6),
          ),
      ];

  static List<BoxShadow> cardShadow(
    BuildContext context, {
    Color? accentGlow,
    double glowAlpha = 0.16,
  }) {
    final dark = isDark(context);
    return [
      BoxShadow(
        color: dark
            ? Colors.black.withAlpha(90)
            : const Color(0xFF1C191F).withAlpha(16),
        blurRadius: dark ? 24 : 18,
        offset: const Offset(0, 8),
      ),
      if (accentGlow != null)
        BoxShadow(
          color: accentGlow.withAlpha(
            (255 * (dark ? glowAlpha : glowAlpha * 0.55)).clamp(0, 255).round(),
          ),
          blurRadius: 28,
          spreadRadius: -6,
          offset: const Offset(0, 8),
        ),
    ];
  }

  static List<BoxShadow> neonGlow(Color color, {double intensity = 1.0}) => [
        BoxShadow(
          color: color.withAlpha((75 * intensity).clamp(0, 255).round()),
          blurRadius: 22 * intensity,
          spreadRadius: -3,
          offset: const Offset(0, 8),
        ),
      ];

  // ── Typography Helpers (Warm Apple SF Pro / Plus Jakarta) ─
  static TextStyle displayStyle(
    BuildContext context, {
    double size = 32,
    FontWeight weight = FontWeight.w700,
    Color? color,
    double letterSpacing = -0.65,
    double height = 1.14,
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
    double size = 16.5,
    FontWeight weight = FontWeight.w600,
    Color? color,
    double letterSpacing = -0.2,
  }) =>
      TextStyle(
        fontFamily: uiFont,
        fontSize: size,
        fontWeight: weight,
        color: color ?? onSurface(context),
        letterSpacing: letterSpacing,
      );

  static TextStyle bodyStyle(
    BuildContext context, {
    double size = 14.5,
    FontWeight weight = FontWeight.w400,
    Color? color,
    double height = 1.38,
  }) =>
      TextStyle(
        fontFamily: uiFont,
        fontSize: size,
        fontWeight: weight,
        color: color ?? onSurface(context),
        height: height,
      );

  /// Clean Apple tabular-numerals metric style (no robotic monospace).
  static TextStyle monoStyle(
    BuildContext context, {
    double size = 12.5,
    FontWeight weight = FontWeight.w500,
    Color? color,
    double letterSpacing = 0.0,
  }) =>
      TextStyle(
        fontFamily: uiFont,
        fontSize: size,
        fontWeight: weight,
        color: color ?? dimText(context),
        letterSpacing: letterSpacing,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  // ── Dark Obsidian-Plum Theme ──────────────────────────────
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: uiFont,
      colorScheme: const ColorScheme.dark(
        primary: roseCrimson,
        onPrimary: Colors.white,
        primaryContainer: darkPrimaryContainer,
        onPrimaryContainer: Color(0xFFFFD9DF),
        secondary: roseCrimsonBright,
        onSecondary: Colors.white,
        surface: darkSurface,
        onSurface: darkOnSurface,
        onSurfaceVariant: darkOnSurfaceVariant,
        outlineVariant: darkOutlineVariant,
        error: kErrorRed,
        onError: Colors.white,
      ),
      scaffoldBackgroundColor: darkBg,
      dividerColor: Colors.white.withAlpha(24),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: displayFont,
          color: darkOnSurface,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: roseCrimson,
          foregroundColor: Colors.white,
          elevation: 0,
          textStyle: TextStyle(
            fontFamily: uiFont,
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: darkSurfaceHigh,
        behavior: SnackBarBehavior.floating,
        elevation: 10,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: Colors.white.withAlpha(32)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: darkSurfaceLow,
        elevation: 18,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
          side: BorderSide(color: Colors.white.withAlpha(30)),
        ),
      ),
    );
  }

  // ── Light iOS 26 Daylight Theme ───────────────────────────
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: uiFont,
      colorScheme: const ColorScheme.light(
        primary: roseCrimsonLightMode,
        onPrimary: Colors.white,
        primaryContainer: lightPrimaryContainer,
        onPrimaryContainer: Color(0xFF680013),
        secondary: roseCrimson,
        onSecondary: Colors.white,
        surface: lightSurfaceLowest,
        onSurface: lightOnSurface,
        onSurfaceVariant: lightOnSurfaceVariant,
        outlineVariant: lightOutlineVariant,
        error: kErrorDark,
        onError: Colors.white,
      ),
      scaffoldBackgroundColor: lightBg,
      dividerColor: const Color(0xFF1C191F).withAlpha(20),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: displayFont,
          color: lightOnSurface,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: roseCrimsonLightMode,
          foregroundColor: Colors.white,
          elevation: 0,
          textStyle: TextStyle(
            fontFamily: uiFont,
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: lightOnSurface,
        behavior: SnackBarBehavior.floating,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: lightSurfaceLowest,
        elevation: 14,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
          side: BorderSide(color: const Color(0xFF1C191F).withAlpha(18)),
        ),
      ),
    );
  }
}
