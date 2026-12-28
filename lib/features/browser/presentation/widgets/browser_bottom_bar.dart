import 'package:flutter/material.dart';

import '../../../../core/themes/app_theme.dart';
import '../../../../core/widgets/cyber_gradient_button.dart';

/// Compact studio browser action bar shown ONLY while browsing an active
/// webpage (hidden on the clean start page so there is zero double-bar clutter!).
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
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLow(context),
        border: Border(
          top: BorderSide(color: AppTheme.hairline(context), width: 1),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              _ToolbarIcon(
                icon: Icons.arrow_back_ios_new_rounded,
                label: 'Back',
                onTap: onBack,
              ),
              _ToolbarIcon(
                icon: Icons.arrow_forward_ios_rounded,
                label: 'Forward',
                onTap: onForward,
              ),
              _ToolbarIcon(
                icon: Icons.home_outlined,
                label: 'Home',
                onTap: onHome,
              ),
              _ToolbarIcon(
                icon: isLoading ? Icons.close_rounded : Icons.refresh_rounded,
                label: isLoading ? 'Stop' : 'Reload',
                onTap: onReload,
                highlighted: isLoading,
              ),
              _ToolbarIcon(
                icon: Icons.history_rounded,
                label: 'History',
                onTap: onHistory,
              ),
              _ToolbarIcon(
                icon: Icons.bookmark_border_rounded,
                label: 'Saved',
                onTap: onBookmarks,
              ),
            ],
          ),
          const SizedBox(height: 8),
          CyberGradientButton(
            label: isFetchingStreams
                ? 'Extracting stream...'
                : isStartPage
                    ? 'Open a video to capture'
                    : 'Capture Stream',
            icon: isFetchingStreams ? null : Icons.download_rounded,
            loading: isFetchingStreams,
            height: 44,
            borderRadius: 12,
            onPressed: isStartPage || isFetchingStreams
                ? null
                : onDownloadPressed,
          ),
        ],
      ),
    );
  }
}

class _ToolbarIcon extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool highlighted;

  const _ToolbarIcon({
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
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: highlighted
                    ? activeColor
                    : AppTheme.onSurface(context),
                size: 18,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.monoStyle(
                  context,
                  size: 9,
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
