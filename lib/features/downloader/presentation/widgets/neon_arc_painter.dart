import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/themes/app_theme.dart';

/// A [CustomPainter] that draws a neon-glowing circular arc with background
/// track and glowing leading tip for download progress.
class NeonArcPainter extends CustomPainter {
  final double progress;
  final Color neonColor;
  final Color glowColor;
  final Color? trackColor;
  final double strokeWidth;

  const NeonArcPainter({
    required this.progress,
    this.neonColor = AppTheme.neonCyan,
    Color? glowColor,
    this.trackColor,
    this.strokeWidth = 9.0,
  }) : glowColor = glowColor ?? const Color(0x4D00E5DF);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - strokeWidth;
    const startAngle = -math.pi / 2;
    final clamped = progress.clamp(0.0, 1.0);
    final sweepAngle = 2 * math.pi * clamped;

    // Background track ring
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = trackColor ?? neonColor.withAlpha(28)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );

    if (sweepAngle <= 0.001) return;

    final rect = Rect.fromCircle(center: center, radius: radius);

    // Outer neon blur glow pass
    canvas.drawArc(
      rect,
      startAngle,
      sweepAngle,
      false,
      Paint()
        ..color = glowColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth + 8
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 11),
    );

    // Main neon gradient arc
    canvas.drawArc(
      rect,
      startAngle,
      sweepAngle,
      false,
      Paint()
        ..shader = SweepGradient(
          startAngle: 0,
          endAngle: math.max(sweepAngle, 0.05),
          colors: [AppTheme.neonPurple, neonColor],
          stops: const [0.0, 1.0],
          transform: const GradientRotation(startAngle),
        ).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round,
    );

    // Glowing tip dot
    final tipAngle = startAngle + sweepAngle;
    final tip = Offset(
      center.dx + radius * math.cos(tipAngle),
      center.dy + radius * math.sin(tipAngle),
    );
    canvas.drawCircle(
      tip,
      strokeWidth * 0.42,
      Paint()..color = AppTheme.kOnGradient,
    );
  }

  @override
  bool shouldRepaint(covariant NeonArcPainter old) =>
      old.progress != progress ||
      old.neonColor != neonColor ||
      old.trackColor != trackColor ||
      old.strokeWidth != strokeWidth;
}

/// An animated pulsing orb used as the hero illustration on the
/// downloader empty state.
class NeonPulseOrb extends StatelessWidget {
  final Animation<double> animation;
  final double size;
  final IconData icon;

  const NeonPulseOrb({
    super.key,
    required this.animation,
    this.size = 84,
    this.icon = Icons.arrow_downward_rounded,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final scale = 1.0 + animation.value * 0.06;
        final glow = 12.0 + animation.value * 18;
        final ringScale = 1.0 + animation.value * 0.14;
        return SizedBox(
          width: size * 1.65,
          height: size * 1.65,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Transform.scale(
                scale: ringScale,
                child: Container(
                  width: size * 1.38,
                  height: size * 1.38,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppTheme.neonCyan
                          .withAlpha(((1 - animation.value) * 65).round() + 18),
                      width: 1.2,
                    ),
                  ),
                ),
              ),
              Container(
                width: size * 1.18,
                height: size * 1.18,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.neonPurple.withAlpha(24),
                  border: Border.all(
                    color: AppTheme.neonPurple.withAlpha(65),
                    width: 1,
                  ),
                ),
              ),
              Transform.scale(
                scale: scale,
                child: Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppTheme.brandGradient,
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.neonCyan.withAlpha(85),
                        blurRadius: glow,
                        spreadRadius: 1,
                      ),
                      BoxShadow(
                        color: AppTheme.neonPurple.withAlpha(70),
                        blurRadius: glow * 1.4,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: Icon(
                    icon,
                    color: AppTheme.kOnGradient,
                    size: size * 0.46,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
