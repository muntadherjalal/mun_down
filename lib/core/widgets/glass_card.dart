import 'dart:ui';

import 'package:flutter/material.dart';

import '../themes/app_theme.dart';

/// Authentic iOS 26 Liquid Glass container featuring:
/// - True frosted backdrop refraction (`BackdropFilter`)
/// - Soft top-to-bottom optical glass sheen gradient
/// - Specular luminous top-edge rim highlight
/// - Optional Apple Music ambient artwork/brand backlighting glow
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final Color? accentColor;
  final double borderAlpha;
  final bool elevated;
  final Color? backgroundColor;
  final double blurSigma;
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
    this.backgroundColor,
    this.blurSigma = 24,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDark(context);
    final radius = BorderRadius.circular(borderRadius);

    final borderColor = accentColor != null
        ? accentColor!.withAlpha(
            (255 * (dark ? borderAlpha : borderAlpha * 0.9)).clamp(0, 255).round(),
          )
        : (dark
            ? Colors.white.withAlpha(36)
            : Colors.white.withAlpha(220));

    final topSheen = dark
        ? (accentColor != null
            ? Color.lerp(const Color(0xFF282230), accentColor!, 0.18)!
                .withAlpha(188)
            : const Color(0xFF2B2434).withAlpha(176))
        : (accentColor != null
            ? Color.lerp(Colors.white, accentColor!, 0.08)!.withAlpha(225)
            : Colors.white.withAlpha(224));

    final bottomFill = dark
        ? (accentColor != null
            ? Color.lerp(const Color(0xFF17131C), accentColor!, 0.12)!
                .withAlpha(196)
            : const Color(0xFF17131C).withAlpha(186))
        : (accentColor != null
            ? Color.lerp(const Color(0xFFF6F5F8), accentColor!, 0.06)!
                .withAlpha(210)
            : const Color(0xFFF9F9FB).withAlpha(206));

    Widget inner = padding != null
        ? Padding(padding: padding!, child: child)
        : child;

    if (onTap != null) {
      inner = Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: radius,
          splashColor: (accentColor ?? AppTheme.primary(context)).withAlpha(32),
          highlightColor: Colors.white.withAlpha(dark ? 14 : 30),
          onTap: onTap,
          child: inner,
        ),
      );
    }

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: elevated
            ? AppTheme.cardShadow(
                context,
                accentGlow: accentColor,
                glowAlpha: 0.24,
              )
            : null,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: radius,
              color: backgroundColor,
              gradient: backgroundColor == null
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [topSheen, bottomFill],
                    )
                  : null,
              border: Border.all(
                color: borderColor,
                width: accentColor != null && borderAlpha >= 0.7 ? 1.5 : 1.0,
              ),
            ),
            child: inner,
          ),
        ),
      ),
    );
  }
}
