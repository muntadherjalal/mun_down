import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../../../../core/themes/app_theme.dart';
import '../../../downloader/presentation/bloc/downloader_bloc.dart';

/// Authentic Apple iOS 26 GPU-shader Liquid Glass floating tab bar powered by
/// `liquid_glass_widgets` (`GlassTabBar.bottom`):
/// - Drag-to-scrub optical liquid lens with jelly squash & stretch physics
/// - Real `lens_content_warp.frag` icon magnification & specular rim refraction
/// - Automatically bridges WebView PlatformViews via `platformViewBackdrop`
class CyberBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTabTapped;
  final DownloaderBloc downloaderBloc;
  final bool overPlatformView;

  const CyberBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTabTapped,
    required this.downloaderBloc,
    this.overPlatformView = false,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = AppTheme.primary(context);
    final inactiveColor = AppTheme.dimText(context);

    return BlocBuilder<DownloaderBloc, DownloaderState>(
      bloc: downloaderBloc,
      builder: (context, state) {
        final isActive = state is DownloaderFetchingState ||
            state is DownloaderProgressState ||
            state is DownloaderPausedState;
        final isPaused = state is DownloaderPausedState;

        return GlassTabBar.bottom(
          selectedIndex: currentIndex,
          onTabSelected: (index) {
            if (index != currentIndex) {
              HapticFeedback.selectionClick();
            }
            onTabTapped(index);
          },
          quality: GlassQuality.premium,
          maskingQuality: MaskingQuality.high,
          platformViewBackdrop: overPlatformView,
          barHeight: 64,
          horizontalPadding: 18,
          verticalPadding: 14,
          selectedIconColor: activeColor,
          selectedLabelColor: activeColor,
          unselectedIconColor: inactiveColor,
          unselectedLabelColor: inactiveColor,
          interactionGlowColor: activeColor,
          tabs: [
            GlassTab(
              icon: const Icon(CupertinoIcons.compass),
              activeIcon: const Icon(CupertinoIcons.compass_fill),
              label: 'Browser',
              glowColor: activeColor,
            ),
            GlassTab(
              icon: _DownloadTabIcon(
                active: false,
                showBadge: isActive,
                badgeColor: isPaused
                    ? AppTheme.warning(context)
                    : activeColor,
              ),
              activeIcon: _DownloadTabIcon(
                active: true,
                showBadge: isActive,
                badgeColor: isPaused
                    ? AppTheme.warning(context)
                    : activeColor,
              ),
              label: 'Downloads',
              glowColor: activeColor,
            ),
            GlassTab(
              icon: const Icon(CupertinoIcons.rectangle_stack),
              activeIcon: const Icon(CupertinoIcons.rectangle_stack_fill),
              label: 'Library',
              glowColor: activeColor,
            ),
            GlassTab(
              icon: const Icon(CupertinoIcons.gear_alt),
              activeIcon: const Icon(CupertinoIcons.gear_alt_fill),
              label: 'Settings',
              glowColor: activeColor,
            ),
          ],
        );
      },
    );
  }
}

class _DownloadTabIcon extends StatelessWidget {
  final bool active;
  final bool showBadge;
  final Color badgeColor;

  const _DownloadTabIcon({
    required this.active,
    required this.showBadge,
    required this.badgeColor,
  });

  @override
  Widget build(BuildContext context) {
    final icon = Icon(
      active
          ? CupertinoIcons.arrow_down_circle_fill
          : CupertinoIcons.arrow_down_circle,
    );
    if (!showBadge) return icon;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        icon,
        Positioned(
          right: -3,
          top: -2,
          child: Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: badgeColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: badgeColor.withAlpha(160),
                  blurRadius: 6,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
