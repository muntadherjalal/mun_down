import 'package:flutter/material.dart';

import '../../../../core/themes/app_theme.dart';

class MetaChip extends StatelessWidget {
  final String text;
  final Color? color;
  final bool filledPrimary;

  const MetaChip({
    super.key,
    required this.text,
    this.color,
    this.filledPrimary = false,
  });

  @override
  Widget build(BuildContext context) {
    final bg = filledPrimary
        ? AppTheme.primary(context)
        : AppTheme.surface(context);
    final fg = filledPrimary
        ? AppTheme.onPrimary(context)
        : (color ?? AppTheme.onSurface(context));

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(5),
        border: filledPrimary
            ? null
            : Border.all(color: AppTheme.hairline(context), width: 1),
      ),
      child: Text(
        text,
        style: AppTheme.monoStyle(
          context,
          size: 10.5,
          weight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}
