import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/themes/app_theme.dart';
import '../../../downloader/presentation/bloc/downloader_bloc.dart';

/// Frosted Cyber Glass 4-tab navigation dock with glowing active capsule
/// and live download progress badge.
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
    final isDark = AppTheme.isDark(context);
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: EdgeInsets.fromLTRB(10, 6, 10, bottomInset > 0 ? bottomInset + 2 : 8),
          decoration: BoxDecoration(
            color: isDark
                ? AppTheme.surface(context).withAlpha(224)
                : AppTheme.surface(context).withAlpha(238),
            border: Border(
              top: BorderSide(
                color: isDark
                    ? AppTheme.neonCyan.withAlpha(32)
                    : AppTheme.glassBorder(context),
                width: 1,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? Colors.black.withAlpha(110)
                    : const Color(0xFF1A1F3C).withAlpha(16),
                blurRadius: 20,
                offset: const Offset(0, -6),
              ),
            ],
          ),
          child: Row(
            children: [
              _NavDockItem(
                icon: Icons.language_rounded,
                activeIcon: Icons.language_rounded,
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
                  final progress = state is DownloaderProgressState
                      ? state.entity.progress
                      : null;
                  final isPaused = state is DownloaderPausedState;
                  return _NavDockItem(
                    icon: Icons.download_outlined,
                    activeIcon: Icons.download_rounded,
                    label: 'Downloads',
                    isSelected: currentIndex == 1,
                    onTap: () => _handleTap(1),
                    showBadge: isActive,
                    badgeColor: isPaused
                        ? AppTheme.kWarningAmber
                        : AppTheme.neonCyan,
                    progressValue: progress,
                  );
                },
              ),
              _NavDockItem(
                icon: Icons.video_library_outlined,
                activeIcon: Icons.video_library_rounded,
                label: 'Library',
                isSelected: currentIndex == 2,
                onTap: () => _handleTap(2),
              ),
              _NavDockItem(
                icon: Icons.tune_rounded,
                activeIcon: Icons.tune_rounded,
                label: 'Settings',
                isSelected: currentIndex == 3,
                onTap: () => _handleTap(3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavDockItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final bool showBadge;
  final Color badgeColor;
  final double? progressValue;

  const _NavDockItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.showBadge = false,
    this.badgeColor = AppTheme.neonCyan,
    this.progressValue,
  });

  @override
  Widget build(BuildContext context) {
    final activeAccent = AppTheme.accentCyan(context);
    final inactiveColor = AppTheme.dimText(context);
    final isDark = AppTheme.isDark(context);

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: isSelected
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppTheme.neonPurple.withAlpha(isDark ? 55 : 26),
                      AppTheme.neonCyan.withAlpha(isDark ? 42 : 22),
                    ],
                  )
                : null,
            border: Border.all(
              color: isSelected
                  ? activeAccent.withAlpha(isDark ? 95 : 80)
                  : Colors.transparent,
              width: 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  if (progressValue != null)
                    SizedBox(
                      width: 26,
                      height: 26,
                      child: CircularProgressIndicator(
                        value: progressValue,
                        strokeWidth: 2,
                        backgroundColor: activeAccent.withAlpha(35),
                        valueColor: AlwaysStoppedAnimation<Color>(activeAccent),
                      ),
                    ),
                  AnimatedScale(
                    scale: isSelected ? 1.08 : 1.0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      isSelected ? activeIcon : icon,
                      size: 20,
                      color: isSelected ? activeAccent : inactiveColor,
                    ),
                  ),
                  if (showBadge && progressValue == null)
                    Positioned(
                      right: -5,
                      top: -3,
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: badgeColor,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppTheme.surface(context),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: badgeColor.withAlpha(140),
                              blurRadius: 6,
                            ),
                          ],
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
                style: TextStyle(
                  color: isSelected ? activeAccent : inactiveColor,
                  fontSize: 10.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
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
