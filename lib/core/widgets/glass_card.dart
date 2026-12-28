import 'package:flutter/material.dart';

import '../themes/app_theme.dart';

/// Architectural tonal surface container with razor-sharp 1px hairline border
/// matching MunDown Studio `DESIGN.md` (Surface Container Low + Outline Variant).
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final Color? accentColor;
  final double borderAlpha;
  final bool elevated;
  final Color? backgroundColor;
  final VoidCallback? onTap;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius = 16,
    this.accentColor,
    this.borderAlpha = 0.5,
    this.elevated = false,
    this.backgroundColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    final borderColor = accentColor != null
        ? accentColor!.withAlpha((255 * borderAlpha).clamp(0, 255).round())
        : AppTheme.hairline(context);

    final decoration = BoxDecoration(
      color: backgroundColor ?? AppTheme.surfaceLow(context),
      borderRadius: radius,
      border: Border.all(
        color: borderColor,
        width: accentColor != null && borderAlpha >= 0.9 ? 1.6 : 1.0,
      ),
      boxShadow: elevated ? AppTheme.cardShadow(context) : null,
    );

    Widget content =
        padding != null ? Padding(padding: padding!, child: child) : child;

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
