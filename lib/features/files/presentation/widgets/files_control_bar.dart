import 'package:flutter/material.dart';

import '../../../../core/themes/app_theme.dart';
import '../pages/files_page.dart';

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
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip(
                    context,
                    label: 'All',
                    icon: Icons.apps_rounded,
                    filter: LibraryFilter.all,
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    context,
                    label: 'Video',
                    icon: Icons.videocam_rounded,
                    filter: LibraryFilter.video,
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    context,
                    label: 'Audio',
                    icon: Icons.audiotrack_rounded,
                    filter: LibraryFilter.audio,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: AppTheme.surface(context),
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: AppTheme.glassBorder(context)),
            ),
            child: Row(
              children: [
                _buildViewModeButton(
                  context,
                  Icons.view_agenda_rounded,
                  ViewMode.list,
                ),
                _buildViewModeButton(
                  context,
                  Icons.grid_view_rounded,
                  ViewMode.grid,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(
    BuildContext context, {
    required String label,
    required IconData icon,
    required LibraryFilter filter,
  }) {
    final isSelected = currentFilter == filter;
    final cyan = AppTheme.accentCyan(context);
    final isDark = AppTheme.isDark(context);

    return GestureDetector(
      onTap: () => onFilterChanged(filter),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
                  colors: [
                    AppTheme.neonPurple.withAlpha(isDark ? 65 : 28),
                    AppTheme.neonCyan.withAlpha(isDark ? 48 : 24),
                  ],
                )
              : null,
          color: isSelected ? null : AppTheme.surface(context),
          border: Border.all(
            color: isSelected
                ? cyan.withAlpha(140)
                : AppTheme.glassBorder(context),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: isSelected ? cyan : AppTheme.dimText(context),
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? cyan : AppTheme.dimText(context),
                fontSize: 12.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildViewModeButton(
    BuildContext context,
    IconData icon,
    ViewMode mode,
  ) {
    final isSelected = viewMode == mode;
    final cyan = AppTheme.accentCyan(context);

    return GestureDetector(
      onTap: () => onViewModeChanged(mode),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: isSelected ? cyan.withAlpha(32) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          size: 18,
          color: isSelected ? cyan : AppTheme.dimText(context),
        ),
      ),
    );
  }
}
