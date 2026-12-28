import 'package:flutter/material.dart';

import '../themes/app_theme.dart';

/// Clean matte architectural backdrop (Obsidian Dark / Studio Paper Light)
/// per MunDown Studio `DESIGN.md` — zero distracting neon corner blobs.
class AmbientBackground extends StatelessWidget {
  final Widget child;
  final bool showTopGlow;
  final bool showBottomGlow;

  const AmbientBackground({
    super.key,
    required this.child,
    this.showTopGlow = false,
    this.showBottomGlow = false,
  });

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppTheme.background(context),
      child: child,
    );
  }
}
