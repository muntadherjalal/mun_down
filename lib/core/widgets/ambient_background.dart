import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../themes/app_theme.dart';

/// Living Apple Music-inspired ambient light canvas.
///
/// Softly drifts warm ruby-crimson, deep plum, and violet light pools behind
/// the UI so iOS 26 Impeller Liquid Glass shaders visibly bend and refract
/// living color as you scroll and interact.
class AmbientBackground extends StatefulWidget {
  final Widget child;
  final bool showTopGlow;
  final bool showBottomGlow;

  const AmbientBackground({
    super.key,
    required this.child,
    this.showTopGlow = true,
    this.showBottomGlow = true,
  });

  @override
  State<AmbientBackground> createState() => _AmbientBackgroundState();
}

class _AmbientBackgroundState extends State<AmbientBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _drift;

  @override
  void initState() {
    super.initState();
    _drift = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 16),
    )..repeat();
  }

  @override
  void dispose() {
    _drift.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppTheme.isDark(context);
    final bg = AppTheme.background(context);

    return ColoredBox(
      color: bg,
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: AnimatedBuilder(
              animation: _drift,
              builder: (context, _) {
                final angle = _drift.value * 2 * math.pi;
                final dx1 = math.sin(angle) * 26;
                final dy1 = math.cos(angle) * 18;
                final dx2 = math.cos(angle) * 28;
                final dy2 = math.sin(angle) * 20;

                return Stack(
                  fit: StackFit.expand,
                  children: [
                    if (widget.showTopGlow)
                      Positioned(
                        top: -110 + dy1,
                        left: -70 + dx1,
                        right: -70 - dx1,
                        child: IgnorePointer(
                          child: Container(
                            height: 390,
                            decoration: BoxDecoration(
                              gradient: RadialGradient(
                                center: const Alignment(-0.15, -0.25),
                                radius: 0.95,
                                colors: [
                                  AppTheme.roseCrimson
                                      .withAlpha(isDark ? 62 : 34),
                                  const Color(0xFF7A1845)
                                      .withAlpha(isDark ? 34 : 16),
                                  bg.withAlpha(0),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (widget.showTopGlow)
                      Positioned(
                        top: 90 - dy2,
                        right: -110 + dx2,
                        child: IgnorePointer(
                          child: Container(
                            width: 300,
                            height: 300,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  const Color(0xFF5E5CE6)
                                      .withAlpha(isDark ? 36 : 18),
                                  bg.withAlpha(0),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (widget.showBottomGlow)
                      Positioned(
                        bottom: -120 + dy2,
                        left: -80 - dx2,
                        child: IgnorePointer(
                          child: Container(
                            width: 340,
                            height: 340,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  AppTheme.roseCrimsonBright
                                      .withAlpha(isDark ? 42 : 22),
                                  bg.withAlpha(0),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          widget.child,
        ],
      ),
    );
  }
}
