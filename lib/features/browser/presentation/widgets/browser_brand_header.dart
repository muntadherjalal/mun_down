import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as lg;

import '../../../../core/themes/app_theme.dart';
import '../../../../core/widgets/cyber_page_header.dart';

/// iOS 26 Large Title "Browser" header with genuine Liquid Glass Shield pill.
class BrowserBrandHeader extends StatelessWidget {
  final Widget? trailing;

  const BrowserBrandHeader({super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDark(context);

    return CyberPageHeader(
      title: 'Browser',
      trailing: trailing ??
          lg.AdaptiveGlass(
            shape: const lg.LiquidRoundedSuperellipse(borderRadius: 999),
            useOwnLayer: true,
            quality: lg.GlassQuality.standard,
            settings: lg.LiquidGlassSettings(
              glassColor: dark
                  ? const Color(0xFF282830).withAlpha(140)
                  : Colors.white.withAlpha(190),
              thickness: 14,
              blur: 14,
              lightIntensity: dark ? 1.1 : 1.4,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    CupertinoIcons.shield_fill,
                    size: 13.5,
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
          ),
    );
  }
}
