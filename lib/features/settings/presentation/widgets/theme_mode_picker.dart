import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/themes/app_theme.dart';

/// 3-card architectural Theme Selector faithfully matching Stitch `Settings.html`
/// (Dark / Light / System mini previews with Vermilion accent dot and 2px active frame).
class ThemeModePicker extends StatelessWidget {
  final ThemeMode currentMode;
  final ValueChanged<ThemeMode> onChanged;

  const ThemeModePicker({
    super.key,
    required this.currentMode,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ThemeCard(
            label: 'Dark',
            mode: ThemeMode.dark,
            selected: currentMode == ThemeMode.dark,
            onTap: () {
              HapticFeedback.selectionClick();
              onChanged(ThemeMode.dark);
            },
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ThemeCard(
            label: 'Light',
            mode: ThemeMode.light,
            selected: currentMode == ThemeMode.light,
            onTap: () {
              HapticFeedback.selectionClick();
              onChanged(ThemeMode.light);
            },
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ThemeCard(
            label: 'System',
            mode: ThemeMode.system,
            selected: currentMode == ThemeMode.system,
            onTap: () {
              HapticFeedback.selectionClick();
              onChanged(ThemeMode.system);
            },
          ),
        ),
      ],
    );
  }
}

class _ThemeCard extends StatelessWidget {
  final String label;
  final ThemeMode mode;
  final bool selected;
  final VoidCallback onTap;

  const _ThemeCard({
    required this.label,
    required this.mode,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primary = AppTheme.primary(context);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 110),
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          color: AppTheme.surfaceLow(context),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? primary : AppTheme.hairline(context),
            width: selected ? 2.0 : 1.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 54,
              width: double.infinity,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: _buildPreview(),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.titleStyle(
                context,
                size: 12.5,
                weight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreview() {
    if (mode == ThemeMode.system) {
      return const Row(
        children: [
          Expanded(child: _MiniStudioPane(dark: true, split: true)),
          Expanded(child: _MiniStudioPane(dark: false, split: true)),
        ],
      );
    }
    return _MiniStudioPane(dark: mode == ThemeMode.dark, split: false);
  }
}

class _MiniStudioPane extends StatelessWidget {
  final bool dark;
  final bool split;

  const _MiniStudioPane({required this.dark, required this.split});

  @override
  Widget build(BuildContext context) {
    final bg = dark ? AppTheme.darkBg : AppTheme.lightBg;
    final topBar =
        dark ? AppTheme.darkSurfaceHighest : AppTheme.lightSurfaceHighest;
    final block = dark ? AppTheme.darkSurface : AppTheme.lightSurface;
    final border =
        dark ? AppTheme.darkOutlineVariant : AppTheme.lightOutlineVariant;

    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: bg,
        border: split ? null : Border.all(color: border, width: 1),
        borderRadius: split ? null : BorderRadius.circular(6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            height: 5,
            width: split ? 16 : 30,
            decoration: BoxDecoration(
              color: topBar,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Container(
                  height: 11,
                  decoration: BoxDecoration(
                    color: split && dark ? AppTheme.vermilion : block,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              if (!split) ...[
                const SizedBox(width: 8),
                Container(
                  width: 11,
                  height: 11,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.vermilion,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
