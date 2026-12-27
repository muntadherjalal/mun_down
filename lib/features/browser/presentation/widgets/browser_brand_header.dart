import 'package:flutter/material.dart';

import '../../../../core/themes/app_theme.dart';
import '../../../../core/widgets/cyber_page_header.dart';

class BrowserBrandHeader extends StatelessWidget {
  final Widget? trailing;

  const BrowserBrandHeader({super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    return CyberPageHeader(
      icon: Icons.language_rounded,
      title: 'Browser',
      trailing: trailing ??
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppTheme.neonCyan.withAlpha(AppTheme.isDark(context) ? 24 : 20),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppTheme.accentCyan(context).withAlpha(80),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.shield_outlined,
                  size: 13,
                  color: AppTheme.accentCyan(context),
                ),
                const SizedBox(width: 4),
                Text(
                  'AdBlock',
                  style: TextStyle(
                    color: AppTheme.accentCyan(context),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ),
    );
  }
}
