import 'package:flutter/material.dart';

import '../themes/app_theme.dart';

/// Razor-sharp vector rendition of the MunDown geometric M + Vermilion arrow
/// brand emblem, matching `assets/icon/app_icon.png` at any resolution.
class MunDownLogoMark extends StatelessWidget {
  final double size;
  final bool showContainer;

  const MunDownLogoMark({
    super.key,
    this.size = 32,
    this.showContainer = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppTheme.isDark(context);
    final letterColor = isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface;
    final arrowColor = AppTheme.primary(context);

    final mark = CustomPaint(
      size: Size.square(showContainer ? size * 0.62 : size),
      painter: _MunDownMarkPainter(
        letterColor: letterColor,
        arrowColor: arrowColor,
      ),
    );

    if (!showContainer) return mark;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkSurfaceLow : AppTheme.lightSurfaceLowest,
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(color: AppTheme.hairline(context), width: 1),
      ),
      child: Center(child: mark),
    );
  }
}

class _MunDownMarkPainter extends CustomPainter {
  final Color letterColor;
  final Color arrowColor;

  const _MunDownMarkPainter({
    required this.letterColor,
    required this.arrowColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final mPaint = Paint()
      ..color = letterColor
      ..style = PaintingStyle.fill;

    // Left pillar + inward shoulder of geometric M
    final leftPath = Path()
      ..moveTo(w * 0.06, h * 0.10)
      ..lineTo(w * 0.24, h * 0.10)
      ..lineTo(w * 0.42, h * 0.30)
      ..lineTo(w * 0.42, h * 0.56)
      ..lineTo(w * 0.24, h * 0.36)
      ..lineTo(w * 0.24, h * 0.90)
      ..lineTo(w * 0.06, h * 0.90)
      ..close();

    // Right pillar + inward shoulder of geometric M
    final rightPath = Path()
      ..moveTo(w * 0.94, h * 0.10)
      ..lineTo(w * 0.76, h * 0.10)
      ..lineTo(w * 0.58, h * 0.30)
      ..lineTo(w * 0.58, h * 0.56)
      ..lineTo(w * 0.76, h * 0.36)
      ..lineTo(w * 0.76, h * 0.90)
      ..lineTo(w * 0.94, h * 0.90)
      ..close();

    canvas.drawPath(leftPath, mPaint);
    canvas.drawPath(rightPath, mPaint);

    // Center Vermilion kinetic downward arrow
    final arrowPaint = Paint()
      ..color = arrowColor
      ..style = PaintingStyle.fill;

    final arrowPath = Path()
      ..moveTo(w * 0.435, h * 0.30)
      ..lineTo(w * 0.50, h * 0.38)
      ..lineTo(w * 0.565, h * 0.30)
      ..lineTo(w * 0.565, h * 0.62)
      ..lineTo(w * 0.67, h * 0.62)
      ..lineTo(w * 0.50, h * 0.84)
      ..lineTo(w * 0.33, h * 0.62)
      ..lineTo(w * 0.435, h * 0.62)
      ..close();

    canvas.drawPath(arrowPath, arrowPaint);
  }

  @override
  bool shouldRepaint(covariant _MunDownMarkPainter old) =>
      old.letterColor != letterColor || old.arrowColor != arrowColor;
}
