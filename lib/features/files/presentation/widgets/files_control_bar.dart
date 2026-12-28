import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../../../../core/themes/app_theme.dart';
import '../pages/files_page.dart';

/// Genuine GPU-shader iOS 26 draggable jelly `GlassSegmentedControl`
/// paired with a circular `GlassIconButton` view-mode switcher.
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
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 14),
      child: Row(
        children: [
          Expanded(
            child: GlassSegmentedControl(
              segments: const [
                GlassSegment(label: 'All'),
                GlassSegment(label: 'Video'),
                GlassSegment(label: 'Audio'),
              ],
              selectedIndex: currentFilter.index,
              onSegmentSelected: (index) {
                HapticFeedback.selectionClick();
                onFilterChanged(LibraryFilter.values[index]);
              },
              useOwnLayer: true,
              quality: GlassQuality.premium,
            ),
          ),
          const SizedBox(width: 10),
          GlassIconButton(
            icon: Icon(
              viewMode == ViewMode.grid
                  ? CupertinoIcons.list_bullet
                  : CupertinoIcons.square_grid_2x2_fill,
              size: 19,
              color: AppTheme.onSurface(context),
            ),
            onPressed: () {
              HapticFeedback.selectionClick();
              onViewModeChanged(
                viewMode == ViewMode.grid ? ViewMode.list : ViewMode.grid,
              );
            },
            useOwnLayer: true,
            quality: GlassQuality.premium,
            size: 40,
          ),
        ],
      ),
    );
  }
}
