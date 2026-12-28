import 'package:flutter/material.dart';

import '../themes/app_theme.dart';
import 'mundown_logo_mark.dart';

/// Unified MunDown Studio top bar pairing the geometric [MunDownLogoMark]
/// with `WixMadeforDisplay` headline typography and a right-aligned monospace
/// telemetry badge or action control.
class CyberPageHeader extends StatelessWidget {
  final IconData? icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;

  const CyberPageHeader({
    super.key,
    this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
      child: Row(
        children: [
          const MunDownLogoMark(size: 32),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.displayStyle(
                    context,
                    size: 20,
                    weight: FontWeight.w700,
                    letterSpacing: -0.35,
                  ),
                ),
                if (subtitle != null && subtitle!.isNotEmpty)
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.monoStyle(
                      context,
                      size: 11,
                      color: AppTheme.dimText(context),
                    ),
                  ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
