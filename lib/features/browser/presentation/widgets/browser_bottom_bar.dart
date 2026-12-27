import 'package:flutter/material.dart';

import '../../../../core/themes/app_theme.dart';
import '../../../../core/widgets/cyber_gradient_button.dart';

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
    final isDark = AppTheme.isDark(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      decoration: BoxDecoration(
        color: isDark
            ? AppTheme.surface(context).withAlpha(240)
            : AppTheme.surface(context),
        border: Border(
          top: BorderSide(color: AppTheme.glassBorder(context), width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withAlpha(70)
                : const Color(0xFF1A1F3C).withAlpha(14),
            blurRadius: 14,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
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
                icon: Icons.home_rounded,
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
                icon: Icons.bookmark_outline_rounded,
                label: 'Saved',
                onTap: onBookmarks,
              ),
            ],
          ),
          const SizedBox(height: 8),
          CyberGradientButton(
            label: isFetchingStreams
                ? 'Extracting media...'
                : isStartPage
                    ? 'Browse a page to download'
                    : 'Download Media',
            icon: isFetchingStreams ? null : Icons.download_rounded,
            loading: isFetchingStreams,
            height: 46,
            borderRadius: 14,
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
    final activeColor = AppTheme.accentCyan(context);
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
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
                    : AppTheme.onSurface(context).withAlpha(190),
                size: 18,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: highlighted ? activeColor : AppTheme.dimText(context),
                  fontSize: 9.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
