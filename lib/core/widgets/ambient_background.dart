import 'package:flutter/material.dart';

import '../themes/app_theme.dart';

/// Lush Apple Music-inspired atmospheric canvas: deep obsidian-plum dark ground
/// with soft diffused crimson-plum light bloom, or crisp sunlit iOS pearl light
/// ground with a warm rose-tinted glow so Liquid Glass surfaces refract depth.
class AmbientBackground extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final isDark = AppTheme.isDark(context);

    return ColoredBox(
      color: AppTheme.background(context),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (showTopGlow)
            Positioned(
              top: -120,
              left: -60,
              right: -60,
              child: IgnorePointer(
                child: Container(
                  height: 360,
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(0.0, -0.35),
                      radius: 0.95,
                      colors: [
                        AppTheme.roseCrimson.withAlpha(isDark ? 48 : 26),
                        const Color(0xFF6B1839).withAlpha(isDark ? 24 : 10),
                        AppTheme.background(context).withAlpha(0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          if (showBottomGlow)
            Positioned(
              bottom: -140,
              right: -80,
              child: IgnorePointer(
                child: Container(
                  width: 320,
                  height: 320,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppTheme.roseCrimsonBright.withAlpha(isDark ? 28 : 16),
                        AppTheme.background(context).withAlpha(0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          child,
        ],
      ),
    );
  }
}
