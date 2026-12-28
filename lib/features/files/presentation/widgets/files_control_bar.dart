import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/themes/app_theme.dart';
import '../pages/files_page.dart';

/// Segmented filter tray + single square view-mode button matching Stitch
/// `MediaLibraryVault.html`.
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
      child: Row(
        children: [
          Flexible(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceLow(context),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.hairline(context)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _FilterTab(
                      label: 'All',
                      selected: currentFilter == LibraryFilter.all,
                      onTap: () => onFilterChanged(LibraryFilter.all),
                    ),
                    const SizedBox(width: 4),
                    _FilterTab(
                      label: 'Video',
                      selected: currentFilter == LibraryFilter.video,
                      onTap: () => onFilterChanged(LibraryFilter.video),
                    ),
                    const SizedBox(width: 4),
                    _FilterTab(
                      label: 'Audio',
                      selected: currentFilter == LibraryFilter.audio,
                      onTap: () => onFilterChanged(LibraryFilter.audio),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const Spacer(),
          const SizedBox(width: 10),
          Material(
            color: AppTheme.surfaceLow(context),
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                HapticFeedback.selectionClick();
                onViewModeChanged(
                  viewMode == ViewMode.list ? ViewMode.grid : ViewMode.list,
                );
              },
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.hairline(context)),
                ),
                child: Icon(
                  viewMode == ViewMode.list
                      ? Icons.grid_view_rounded
                      : Icons.view_agenda_outlined,
                  size: 18,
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

class _FilterTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 110),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppTheme.surfaceHighest(context) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: AppTheme.titleStyle(
            context,
            size: 12.5,
            weight: FontWeight.w600,
            color: selected
                ? AppTheme.onSurface(context)
                : AppTheme.dimText(context),
          ),
        ),
      ),
    );
  }
}
