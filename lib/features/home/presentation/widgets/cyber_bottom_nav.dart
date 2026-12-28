import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/themes/app_theme.dart';
import '../../../downloader/presentation/bloc/downloader_bloc.dart';

/// Authentic Apple iOS 26 Liquid Glass floating pill tab bar:
/// - High-blur frosted refractive capsule floating cleanly over scrolling media
/// - Luminous specular top-rim highlight
/// - Curved translucent glass lens bubble behind the active Rose-Crimson tab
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
    final dark = AppTheme.isDark(context);
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        18,
        0,
        18,
        bottomInset > 0 ? bottomInset + 6 : 16,
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          boxShadow: AppTheme.dockShadow(context),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: dark
                      ? [
                          const Color(0xFF2E2736).withAlpha(205),
                          const Color(0xFF191420).withAlpha(220),
                        ]
                      : [
                          Colors.white.withAlpha(232),
                          const Color(0xFFF3F2F7).withAlpha(224),
                        ],
                ),
                border: Border.all(
                  color: dark
                      ? Colors.white.withAlpha(48)
                      : Colors.white.withAlpha(245),
                  width: 1.1,
                ),
              ),
              child: Row(
                children: [
                  _LiquidTabItem(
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
                      return _LiquidTabItem(
                        icon: Icons.arrow_circle_down_outlined,
                        activeIcon: Icons.arrow_circle_down_rounded,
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
                  _LiquidTabItem(
                    icon: Icons.video_library_outlined,
                    activeIcon: Icons.video_library_rounded,
                    label: 'Library',
                    isSelected: currentIndex == 2,
                    onTap: () => _handleTap(2),
                  ),
                  _LiquidTabItem(
                    icon: Icons.settings_outlined,
                    activeIcon: Icons.settings_rounded,
                    label: 'Settings',
                    isSelected: currentIndex == 3,
                    onTap: () => _handleTap(3),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LiquidTabItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final bool showDot;
  final Color? dotColor;

  const _LiquidTabItem({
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
    final dark = AppTheme.isDark(context);
    final activeColor = AppTheme.primary(context);
    final inactiveColor = AppTheme.dimText(context);

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: const Cubic(0.2, 0.8, 0.2, 1),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            gradient: isSelected
                ? LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: dark
                        ? [
                            Colors.white.withAlpha(42),
                            AppTheme.roseCrimson.withAlpha(32),
                          ]
                        : [
                            Colors.white,
                            const Color(0xFFFFEDF0),
                          ],
                  )
                : null,
            border: isSelected
                ? Border.all(
                    color: dark
                        ? Colors.white.withAlpha(56)
                        : AppTheme.roseCrimson.withAlpha(55),
                    width: 0.9,
                  )
                : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  AnimatedScale(
                    scale: isSelected ? 1.08 : 1.0,
                    duration: const Duration(milliseconds: 180),
                    child: Icon(
                      isSelected ? activeIcon : icon,
                      size: 22,
                      color: isSelected ? activeColor : inactiveColor,
                    ),
                  ),
                  if (showDot && !isSelected)
                    Positioned(
                      right: -4,
                      top: -2,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: dotColor ?? activeColor,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: (dotColor ?? activeColor).withAlpha(150),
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
                style: AppTheme.titleStyle(
                  context,
                  size: 10.5,
                  weight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? activeColor : inactiveColor,
                  letterSpacing: 0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
