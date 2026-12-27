import 'package:flutter/material.dart';

import '../themes/app_theme.dart';

/// Soft Cyber Glass ambient backdrop with subtle corner neon radial glows.
///
/// Adapts opacity automatically for dark and light themes so every screen
/// shares a cohesive atmospheric depth without distracting from content.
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
    final purpleAlpha = isDark ? 42 : 22;
    final cyanAlpha = isDark ? 34 : 18;

    return ColoredBox(
      color: AppTheme.background(context),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (showTopGlow)
            Positioned(
              top: -110,
              left: -80,
              child: IgnorePointer(
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppTheme.neonPurple.withAlpha(purpleAlpha),
                        AppTheme.neonPurple.withAlpha(0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          if (showBottomGlow)
            Positioned(
              bottom: -100,
              right: -90,
              child: IgnorePointer(
                child: Container(
                  width: 320,
                  height: 320,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppTheme.neonCyan.withAlpha(cyanAlpha),
                        AppTheme.neonCyan.withAlpha(0),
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
