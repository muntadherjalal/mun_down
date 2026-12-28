import 'package:flutter/material.dart';

import '../../../../core/themes/app_theme.dart';
import '../../../../core/widgets/cyber_page_header.dart';

/// Top bar matching Stitch `BrowserStart.html`: MunDown emblem + title +
/// vermilion-dotted Shield pill.
class BrowserBrandHeader extends StatelessWidget {
  final Widget? trailing;

  const BrowserBrandHeader({super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    return CyberPageHeader(
      title: 'MunDown',
      trailing: trailing ??
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppTheme.surfaceLow(context),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppTheme.hairline(context)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.primary(context),
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  Icons.shield_outlined,
                  size: 13,
                  color: AppTheme.onSurface(context),
                ),
                const SizedBox(width: 4),
                Text(
                  'SHIELD',
                  style: AppTheme.monoStyle(
                    context,
                    size: 10.5,
                    weight: FontWeight.w600,
                    color: AppTheme.dimText(context),
                  ),
                ),
              ],
            ),
          ),
    );
  }
}
