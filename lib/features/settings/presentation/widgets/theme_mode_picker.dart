import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/themes/app_theme.dart';

/// 3 sleek iOS 26 Theme Preview Cards (Dark / Light / System) with glowing
/// Rose-Crimson active ring matching our approved visual showcase.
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
          child: _IosThemeTile(
            label: 'Dark',
            mode: ThemeMode.dark,
            selected: currentMode == ThemeMode.dark,
            onTap: () {
              HapticFeedback.selectionClick();
              onChanged(ThemeMode.dark);
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _IosThemeTile(
            label: 'Light',
            mode: ThemeMode.light,
            selected: currentMode == ThemeMode.light,
            onTap: () {
              HapticFeedback.selectionClick();
              onChanged(ThemeMode.light);
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _IosThemeTile(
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

class _IosThemeTile extends StatelessWidget {
  final String label;
  final ThemeMode mode;
  final bool selected;
  final VoidCallback onTap;

  const _IosThemeTile({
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
      child: Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 92,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: selected ? primary : AppTheme.hairline(context),
                width: selected ? 2.2 : 1.0,
              ),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: primary.withAlpha(85),
                        blurRadius: 16,
                        spreadRadius: -2,
                      ),
                    ]
                  : null,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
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
              size: 13,
              weight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected
                  ? AppTheme.onSurface(context)
                  : AppTheme.dimText(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreview() {
    if (mode == ThemeMode.system) {
      return const Row(
        children: [
          Expanded(child: _MiniPhonePreview(dark: true, split: true)),
          Expanded(child: _MiniPhonePreview(dark: false, split: true)),
        ],
      );
    }
    return _MiniPhonePreview(dark: mode == ThemeMode.dark, split: false);
  }
}

class _MiniPhonePreview extends StatelessWidget {
  final bool dark;
  final bool split;

  const _MiniPhonePreview({required this.dark, required this.split});

  @override
  Widget build(BuildContext context) {
    final bg = dark ? const Color(0xFF141118) : const Color(0xFFF5F5F7);
    final card = dark ? const Color(0xFF26212E) : Colors.white;
    final line = dark ? Colors.white.withAlpha(45) : Colors.black.withAlpha(28);

    return Container(
      color: bg,
      padding: const EdgeInsets.all(8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: card,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: AppTheme.badgeBlue,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Container(
                        height: 3.5,
                        decoration: BoxDecoration(
                          color: line,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: AppTheme.badgeOrange,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Container(
                        height: 3.5,
                        decoration: BoxDecoration(
                          color: line,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Mini bottom glass pill
          Container(
            height: 12,
            padding: const EdgeInsets.symmetric(horizontal: 5),
            decoration: BoxDecoration(
              color: card,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Container(
                  width: 5,
                  height: 5,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.roseCrimson,
                  ),
                ),
                if (!split) ...[
                  Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: line,
                    ),
                  ),
                  Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: line,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
