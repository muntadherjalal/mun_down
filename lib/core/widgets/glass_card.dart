import 'package:flutter/material.dart';

import '../themes/app_theme.dart';

/// Reusable Cyber Glass surface container with translucent fill, subtle sheen,
/// hairline specular border, and optional accent glow.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final Color? accentColor;
  final double borderAlpha;
  final bool elevated;
  final VoidCallback? onTap;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius = 20,
    this.accentColor,
    this.borderAlpha = 0.24,
    this.elevated = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDark(context);
    final radius = BorderRadius.circular(borderRadius);
    final borderColor = accentColor != null
        ? accentColor!.withAlpha((255 * (dark ? borderAlpha : borderAlpha * 1.15)).round())
        : AppTheme.glassBorder(context);

    final gradientColors = dark
        ? [
            Color.lerp(AppTheme.elevatedSurface(context), Colors.white, 0.03)!
                .withAlpha(220),
            AppTheme.surface(context).withAlpha(210),
          ]
        : [
            AppTheme.surface(context),
            AppTheme.elevatedSurface(context),
          ];

    final decoration = BoxDecoration(
      borderRadius: radius,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: gradientColors,
      ),
      border: Border.all(color: borderColor, width: 1.1),
      boxShadow: elevated
          ? AppTheme.cardShadow(context, accentGlow: accentColor)
          : null,
    );

    Widget content = padding != null
        ? Padding(padding: padding!, child: child)
        : child;

    if (onTap != null) {
      content = Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: content,
        ),
      );
    }

    return Container(
      margin: margin,
      decoration: decoration,
      child: ClipRRect(borderRadius: radius, child: content),
    );
  }
}
