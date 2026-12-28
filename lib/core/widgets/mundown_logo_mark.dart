import 'package:flutter/material.dart';

import '../themes/app_theme.dart';

/// Displays the flagship Pearl Liquid Glass × Crimson Wave-Arrow MunDown icon
/// (`assets/icon/app_icon.png`) framed in a smooth iOS squircle with subtle
/// specular rim and ambient ruby glow.
class MunDownLogoMark extends StatelessWidget {
  final double size;
  final bool showContainer;

  const MunDownLogoMark({
    super.key,
    this.size = 44,
    this.showContainer = true,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(size * 0.24);
    final image = ClipRRect(
      borderRadius: radius,
      child: Image.asset(
        'assets/icon/app_icon.png',
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFE8EAEE), Color(0xFFCFD4DC)],
            ),
          ),
          child: Icon(
            Icons.graphic_eq_rounded,
            color: AppTheme.roseCrimson,
            size: size * 0.56,
          ),
        ),
      ),
    );

    if (!showContainer) return image;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(
          color: Colors.white.withAlpha(AppTheme.isDark(context) ? 75 : 210),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.roseCrimson.withAlpha(
              AppTheme.isDark(context) ? 70 : 40,
            ),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: image,
    );
  }
}
