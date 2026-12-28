import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as lg;

import '../themes/app_theme.dart';

/// Genuine GPU-shader iOS 26 Liquid Glass surface powered by
/// `liquid_glass_widgets` (`AdaptiveGlass` + `LiquidRoundedSuperellipse`).
///
/// Set [solid] to `true` when hosting interactive glass controls like
/// `GlassSwitch` or `GlassSegmentedControl` so they retain unclipped jump
/// physics and full optical refraction (per Apple Liquid Glass architecture).
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final Color? accentColor;
  final double borderAlpha;
  final bool elevated;
  final bool solid;
  final bool premium;
  final VoidCallback? onTap;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius = 24,
    this.accentColor,
    this.borderAlpha = 0.28,
    this.elevated = true,
    this.solid = false,
    this.premium = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDark(context);
    final shape = ContinuousRectangleBorder(
      borderRadius: BorderRadius.circular(borderRadius * 1.45),
    );

    Widget content =
        padding != null ? Padding(padding: padding!, child: child) : child;

    if (onTap != null) {
      content = Material(
        color: Colors.transparent,
        child: InkWell(
          customBorder: shape,
          splashColor: (accentColor ?? AppTheme.primary(context)).withAlpha(32),
          highlightColor: Colors.white.withAlpha(dark ? 16 : 36),
          onTap: onTap,
          child: content,
        ),
      );
    }

    if (solid) {
      return Container(
        margin: margin,
        decoration: ShapeDecoration(
          color: dark
              ? const Color(0xCC1C1823)
              : Colors.white.withAlpha(235),
          shape: ContinuousRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius * 1.45),
            side: BorderSide(
              color: dark
                  ? Colors.white.withAlpha(26)
                  : Colors.black.withAlpha(14),
              width: 1,
            ),
          ),
          shadows: elevated ? AppTheme.cardShadow(context) : null,
        ),
        child: ClipPath(
          clipper: ShapeBorderClipper(shape: shape),
          child: content,
        ),
      );
    }

    final tintColor = accentColor != null
        ? accentColor!.withAlpha(dark ? 34 : 22)
        : (dark
            ? Colors.white.withAlpha(18)
            : Colors.white.withAlpha(165));

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: elevated
            ? AppTheme.cardShadow(
                context,
                accentGlow: accentColor,
                glowAlpha: 0.22,
              )
            : null,
      ),
      child: lg.AdaptiveGlass(
        shape: lg.LiquidRoundedSuperellipse(borderRadius: borderRadius),
        quality: premium ? lg.GlassQuality.premium : lg.GlassQuality.standard,
        useOwnLayer: true,
        settings: lg.LiquidGlassSettings(
          thickness: premium ? 24 : 18,
          blur: dark ? 14 : 12,
          glassColor: tintColor,
        ),
        child: content,
      ),
    );
  }
}
