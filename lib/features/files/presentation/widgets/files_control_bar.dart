import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/themes/app_theme.dart';
import '../pages/files_page.dart';

/// Full-width iOS 26 Liquid Glass segmented pill (`All` / `Video` / `Audio`)
/// matching our approved Apple Music × iOS 26 showcase.
class FilesControlBar extends StatelessWidget {
  final LibraryFilter currentFilter;
  final ValueChanged<LibraryFilter> onFilterChanged;
  final ViewMode viewMode;
  final ValueChanged<ViewMode> onViewModeChanged;

  const FilesControlBar({
    super.key,
    required this.currentFilter,
    required this.onFilterChanged,
    required this.viewMode,
    required this.onViewModeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDark(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 14),
      child: Row(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: dark
                        ? Colors.white.withAlpha(20)
                        : Colors.black.withAlpha(12),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: dark
                          ? Colors.white.withAlpha(32)
                          : Colors.white.withAlpha(210),
                    ),
                  ),
                  child: Row(
                    children: [
                      _SegmentPill(
                        label: 'All',
                        selected: currentFilter == LibraryFilter.all,
                        onTap: () => onFilterChanged(LibraryFilter.all),
                      ),
                      _SegmentPill(
                        label: 'Video',
                        selected: currentFilter == LibraryFilter.video,
                        onTap: () => onFilterChanged(LibraryFilter.video),
                      ),
                      _SegmentPill(
                        label: 'Audio',
                        selected: currentFilter == LibraryFilter.audio,
                        onTap: () => onFilterChanged(LibraryFilter.audio),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Material(
            color: dark
                ? Colors.white.withAlpha(20)
                : Colors.white.withAlpha(220),
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () {
                HapticFeedback.selectionClick();
                onViewModeChanged(
                  viewMode == ViewMode.grid ? ViewMode.list : ViewMode.grid,
                );
              },
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: dark
                        ? Colors.white.withAlpha(34)
                        : Colors.black.withAlpha(14),
                  ),
                ),
                child: Icon(
                  viewMode == ViewMode.grid
                      ? Icons.view_list_rounded
                      : Icons.grid_view_rounded,
                  size: 19,
                  color: AppTheme.onSurface(context),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SegmentPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDark(context);

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: const Cubic(0.2, 0.8, 0.2, 1),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected
                ? (dark ? Colors.white.withAlpha(42) : Colors.white)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
            border: selected
                ? Border.all(
                    color: dark
                        ? Colors.white.withAlpha(56)
                        : Colors.black.withAlpha(12),
                    width: 0.8,
                  )
                : null,
          ),
          child: Center(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.titleStyle(
                context,
                size: 13.5,
                weight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected
                    ? AppTheme.onSurface(context)
                    : AppTheme.dimText(context),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
