import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/themes/app_theme.dart';
import '../../../downloader/presentation/bloc/downloader_bloc.dart';

/// Unified floating full-pill 4-tab navigation dock matching MunDown Studio
/// `DESIGN.md` — solid Electric Vermilion active capsule on a 1px hairline
/// obsidian/paper dock with deep floating elevation.
class CyberBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTabTapped;
  final DownloaderBloc downloaderBloc;

  const CyberBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTabTapped,
    required this.downloaderBloc,
  });

  void _handleTap(int index) {
    if (index != currentIndex) {
      HapticFeedback.selectionClick();
    }
    onTabTapped(index);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Container(
      color: AppTheme.background(context),
      padding: EdgeInsets.fromLTRB(
        18,
        8,
        18,
        bottomInset > 0 ? bottomInset + 6 : 14,
      ),
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: AppTheme.surfaceLow(context),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: AppTheme.hairline(context), width: 1),
          boxShadow: AppTheme.dockShadow(context),
        ),
        child: Row(
          children: [
            _DockTab(
              icon: Icons.explore_outlined,
              activeIcon: Icons.explore_rounded,
              label: 'Browser',
              isSelected: currentIndex == 0,
              onTap: () => _handleTap(0),
            ),
            BlocBuilder<DownloaderBloc, DownloaderState>(
              bloc: downloaderBloc,
              builder: (context, state) {
                final isActive = state is DownloaderFetchingState ||
                    state is DownloaderProgressState ||
                    state is DownloaderPausedState;
                final isPaused = state is DownloaderPausedState;
                return _DockTab(
                  icon: Icons.download_outlined,
                  activeIcon: Icons.download_rounded,
                  label: 'Downloads',
                  isSelected: currentIndex == 1,
                  onTap: () => _handleTap(1),
                  showDot: isActive,
                  dotColor: isPaused
                      ? AppTheme.warning(context)
                      : AppTheme.primary(context),
                );
              },
            ),
            _DockTab(
              icon: Icons.video_library_outlined,
              activeIcon: Icons.video_library_rounded,
              label: 'Library',
              isSelected: currentIndex == 2,
              onTap: () => _handleTap(2),
            ),
            _DockTab(
              icon: Icons.tune_rounded,
              activeIcon: Icons.tune_rounded,
              label: 'Settings',
              isSelected: currentIndex == 3,
              onTap: () => _handleTap(3),
            ),
          ],
        ),
      ),
    );
  }
}

class _DockTab extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final bool showDot;
  final Color? dotColor;

  const _DockTab({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.showDot = false,
    this.dotColor,
  });

  @override
  Widget build(BuildContext context) {
    final activeBg = AppTheme.primary(context);
    final activeFg = AppTheme.onPrimary(context);
    final inactiveFg = AppTheme.dimText(context);

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          decoration: BoxDecoration(
            color: isSelected ? activeBg : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(
                    isSelected ? activeIcon : icon,
                    size: 20,
                    color: isSelected ? activeFg : inactiveFg,
                  ),
                  if (showDot && !isSelected)
                    Positioned(
                      right: -4,
                      top: -2,
                      child: Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: dotColor ?? AppTheme.primary(context),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.titleStyle(
                  context,
                  size: 10.5,
                  weight: FontWeight.w600,
                  color: isSelected ? activeFg : inactiveFg,
                  letterSpacing: 0.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
