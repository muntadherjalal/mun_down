import 'package:flutter/material.dart';

import '../../../../core/themes/app_theme.dart';
import '../../../../core/widgets/cyber_page_header.dart';

/// iOS 26 Large Title "Browser" header with subtle Liquid Glass Shield badge.
class BrowserBrandHeader extends StatelessWidget {
  final Widget? trailing;

  const BrowserBrandHeader({super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDark(context);

    return CyberPageHeader(
      title: 'Browser',
      trailing: trailing ??
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
            decoration: BoxDecoration(
              color: dark
                  ? Colors.white.withAlpha(18)
                  : Colors.white.withAlpha(220),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: dark
                    ? Colors.white.withAlpha(36)
                    : Colors.black.withAlpha(16),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.shield_rounded,
                  size: 14,
                  color: AppTheme.primary(context),
                ),
                const SizedBox(width: 5),
                Text(
                  'Shield',
                  style: AppTheme.titleStyle(
                    context,
                    size: 12,
                    weight: FontWeight.w600,
                    color: AppTheme.onSurface(context),
                  ),
                ),
              ],
            ),
          ),
    );
  }
}
