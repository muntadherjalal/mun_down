import 'package:flutter/material.dart';

import '../themes/app_theme.dart';

/// Smooth animated shimmer skeleton block (zero external packages).
class CyberShimmer extends StatefulWidget {
  final double? width;
  final double height;
  final double borderRadius;

  const CyberShimmer({
    super.key,
    this.width,
    required this.height,
    this.borderRadius = 8,
  });

  @override
  State<CyberShimmer> createState() => _CyberShimmerState();
}

class _CyberShimmerState extends State<CyberShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = AppTheme.onSurface(context);
    final baseAlpha = AppTheme.isDark(context) ? 18 : 16;
    final highlightAlpha = AppTheme.isDark(context) ? 44 : 34;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final slide = (_controller.value * 2.4) - 0.7;
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              begin: Alignment(slide - 0.8, 0),
              end: Alignment(slide + 0.8, 0),
              colors: [
                base.withAlpha(baseAlpha),
                base.withAlpha(highlightAlpha),
                base.withAlpha(baseAlpha),
              ],
            ),
          ),
        );
      },
    );
  }
}
