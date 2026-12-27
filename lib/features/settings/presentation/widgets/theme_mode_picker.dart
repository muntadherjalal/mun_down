import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/themes/app_theme.dart';

/// Visual 3-card interactive Theme selector (Dark / Light / System)
/// with live mini UI previews and instant one-tap switching.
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
          child: _ThemePreviewCard(
            label: 'Dark',
            icon: Icons.dark_mode_rounded,
            mode: ThemeMode.dark,
            isSelected: currentMode == ThemeMode.dark,
            onTap: () {
              HapticFeedback.selectionClick();
              onChanged(ThemeMode.dark);
            },
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ThemePreviewCard(
            label: 'Light',
            icon: Icons.light_mode_rounded,
            mode: ThemeMode.light,
            isSelected: currentMode == ThemeMode.light,
            onTap: () {
              HapticFeedback.selectionClick();
              onChanged(ThemeMode.light);
            },
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ThemePreviewCard(
            label: 'System',
            icon: Icons.phone_android_rounded,
            mode: ThemeMode.system,
            isSelected: currentMode == ThemeMode.system,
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

class _ThemePreviewCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final ThemeMode mode;
  final bool isSelected;
  final VoidCallback onTap;

  const _ThemePreviewCard({
    required this.label,
    required this.icon,
    required this.mode,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cyan = AppTheme.accentCyan(context);
    final isDark = AppTheme.isDark(context);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isSelected
              ? cyan.withAlpha(isDark ? 28 : 20)
              : AppTheme.surface(context),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? cyan : AppTheme.glassBorder(context),
            width: isSelected ? 1.6 : 1,
          ),
          boxShadow: isSelected
              ? AppTheme.cardShadow(
                  context,
                  accentGlow: AppTheme.neonCyan,
                  glowAlpha: 0.16,
                )
              : null,
        ),
        child: Column(
          children: [
            // Mini UI preview window
            SizedBox(
              height: 46,
              width: double.infinity,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: _buildMiniPreview(),
              ),
            ),
            const SizedBox(height: 9),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isSelected ? Icons.check_circle_rounded : icon,
                  size: 14,
                  color: isSelected ? cyan : AppTheme.dimText(context),
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isSelected
                          ? AppTheme.onSurface(context)
                          : AppTheme.dimText(context),
                      fontSize: 12,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniPreview() {
    if (mode == ThemeMode.system) {
      return Row(
        children: [
          Expanded(child: _MiniThemeHalf(dark: true)),
          Expanded(child: _MiniThemeHalf(dark: false)),
        ],
      );
    }
    return _MiniThemeHalf(dark: mode == ThemeMode.dark);
  }
}

class _MiniThemeHalf extends StatelessWidget {
  final bool dark;

  const _MiniThemeHalf({required this.dark});

  @override
  Widget build(BuildContext context) {
    final bg = dark ? AppTheme.kDeepBg : AppTheme.lightTheme.scaffoldBackgroundColor;
    final card = dark ? AppTheme.kElevatedSurface : AppTheme.lightTheme.colorScheme.surface;
    final bar = dark ? AppTheme.neonCyan : AppTheme.neonPurple;

    return Container(
      color: bg,
      padding: const EdgeInsets.all(6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            height: 5,
            width: 24,
            decoration: BoxDecoration(
              color: bar,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          Container(
            height: 16,
            width: double.infinity,
            decoration: BoxDecoration(
              color: card,
              borderRadius: BorderRadius.circular(5),
              border: Border.all(
                color: bar.withAlpha(80),
                width: 0.7,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
