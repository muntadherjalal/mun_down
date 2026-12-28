import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../../core/themes/app_theme.dart';
import '../../../../core/widgets/cyber_gradient_button.dart';

/// Compact Liquid Glass browser toolbar shown only while browsing a live site,
/// positioned cleanly above the floating iOS 26 tab bar.
class BrowserBottomBar extends StatelessWidget {
  final bool isStartPage;
  final bool isLoading;
  final bool isFetchingStreams;
  final VoidCallback onBack;
  final VoidCallback onForward;
  final VoidCallback onHome;
  final VoidCallback onReload;
  final VoidCallback onHistory;
  final VoidCallback onBookmarks;
  final VoidCallback onDownloadPressed;

  const BrowserBottomBar({
    super.key,
    required this.isStartPage,
    required this.isLoading,
    required this.isFetchingStreams,
    required this.onBack,
    required this.onForward,
    required this.onHome,
    required this.onReload,
    required this.onHistory,
    required this.onBookmarks,
    required this.onDownloadPressed,
  });

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDark(context);
    final bottomReserve = MediaQuery.of(context).padding.bottom + 84;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          padding: EdgeInsets.fromLTRB(16, 10, 16, bottomReserve),
          decoration: BoxDecoration(
            color: dark
                ? AppTheme.darkSurfaceLow.withAlpha(225)
                : Colors.white.withAlpha(235),
            border: Border(
              top: BorderSide(color: AppTheme.hairline(context), width: 0.9),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  _GlassToolbarBtn(
                    icon: Icons.arrow_back_ios_new_rounded,
                    label: 'Back',
                    onTap: onBack,
                  ),
                  _GlassToolbarBtn(
                    icon: Icons.arrow_forward_ios_rounded,
                    label: 'Forward',
                    onTap: onForward,
                  ),
                  _GlassToolbarBtn(
                    icon: Icons.home_rounded,
                    label: 'Home',
                    onTap: onHome,
                  ),
                  _GlassToolbarBtn(
                    icon:
                        isLoading ? Icons.close_rounded : Icons.refresh_rounded,
                    label: isLoading ? 'Stop' : 'Reload',
                    onTap: onReload,
                    highlighted: isLoading,
                  ),
                  _GlassToolbarBtn(
                    icon: Icons.history_rounded,
                    label: 'History',
                    onTap: onHistory,
                  ),
                  _GlassToolbarBtn(
                    icon: Icons.bookmark_outline_rounded,
                    label: 'Saved',
                    onTap: onBookmarks,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              CyberGradientButton(
                label: isFetchingStreams
                    ? 'Finding streams...'
                    : isStartPage
                        ? 'Open a video to download'
                        : 'Download Media',
                icon: isFetchingStreams ? null : Icons.arrow_downward_rounded,
                loading: isFetchingStreams,
                height: 46,
                borderRadius: 999,
                onPressed: isStartPage || isFetchingStreams
                    ? null
                    : onDownloadPressed,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlassToolbarBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool highlighted;

  const _GlassToolbarBtn({
    required this.icon,
    required this.label,
    required this.onTap,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = AppTheme.primary(context);
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 5),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: highlighted
                    ? activeColor
                    : AppTheme.onSurface(context),
                size: 19,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.titleStyle(
                  context,
                  size: 10,
                  weight: FontWeight.w500,
                  color: highlighted ? activeColor : AppTheme.dimText(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
