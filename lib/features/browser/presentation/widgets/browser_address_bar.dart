import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as lg;

import '../../../../core/themes/app_theme.dart';

/// iOS 26 Liquid Glass capsule address bar shown when browsing a live site.
class BrowserAddressBar extends StatelessWidget {
  final TextEditingController controller;
  final String currentUrl;
  final bool isLoading;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onHome;

  const BrowserAddressBar({
    super.key,
    required this.controller,
    required this.currentUrl,
    required this.isLoading,
    required this.onSubmitted,
    required this.onHome,
  });

  bool get _isSecure => currentUrl.startsWith('https://');

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDark(context);
    final primary = AppTheme.primary(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: Row(
        children: [
          lg.GlassIconButton(
            icon: const Icon(CupertinoIcons.house),
            onPressed: onHome,
            useOwnLayer: true,
            size: 40,
            iconSize: 18,
            iconColor: AppTheme.onSurface(context),
            quality: lg.GlassQuality.standard,
            settings: lg.LiquidGlassSettings(
              glassColor: dark
                  ? const Color(0xFF282830).withAlpha(160)
                  : Colors.white.withAlpha(200),
              thickness: 14,
              blur: 14,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: lg.AdaptiveGlass(
              shape: const lg.LiquidRoundedSuperellipse(borderRadius: 999),
              useOwnLayer: true,
              quality: lg.GlassQuality.standard,
              settings: lg.LiquidGlassSettings(
                glassColor: isLoading
                    ? primary.withAlpha(dark ? 45 : 32)
                    : (dark
                        ? const Color(0xFF26262E).withAlpha(165)
                        : Colors.white.withAlpha(205)),
                thickness: 16,
                blur: 16,
                lightIntensity: dark ? 1.15 : 1.4,
              ),
              child: SizedBox(
                height: 40,
                child: Row(
                  children: [
                    const SizedBox(width: 13),
                    Icon(
                      _isSecure
                          ? CupertinoIcons.lock_fill
                          : CupertinoIcons.globe,
                      size: 13.5,
                      color: _isSecure
                          ? AppTheme.success(context)
                          : AppTheme.dimText(context),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: controller,
                        style: AppTheme.monoStyle(
                          context,
                          size: 12.5,
                          color: AppTheme.onSurface(context),
                          letterSpacing: 0,
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          filled: false,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          hintText: 'Paste URL or search web...',
                          hintStyle: AppTheme.bodyStyle(
                            context,
                            size: 13.5,
                            color: AppTheme.dimText(context),
                          ),
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 10),
                        ),
                        textInputAction: TextInputAction.go,
                        onSubmitted: onSubmitted,
                      ),
                    ),
                    if (controller.text.isNotEmpty)
                      IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 34,
                          minHeight: 34,
                        ),
                        icon: Icon(
                          CupertinoIcons.xmark_circle_fill,
                          size: 16,
                          color: AppTheme.dimText(context),
                        ),
                        onPressed: controller.clear,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
