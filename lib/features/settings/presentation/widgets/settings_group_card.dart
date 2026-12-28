import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/themes/app_theme.dart';
import '../../../../core/widgets/glass_card.dart';

class SettingsSectionLabel extends StatelessWidget {
  final String title;

  const SettingsSectionLabel({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Text(
        title.toUpperCase(),
        style: AppTheme.titleStyle(
          context,
          size: 11.5,
          weight: FontWeight.w700,
          color: AppTheme.dimText(context),
          letterSpacing: 1.1,
        ),
      ),
    );
  }
}

/// Architectural preference tray matching Stitch `Settings.html`.
class SettingsGroupCard extends StatelessWidget {
  final List<Widget> children;

  const SettingsGroupCard({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    final separated = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      separated.add(children[i]);
      if (i != children.length - 1) {
        separated.add(
          Divider(height: 1, color: AppTheme.hairline(context)),
        );
      }
    }

    return GlassCard(
      borderRadius: 16,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: separated,
      ),
    );
  }
}

/// Clean preference action row matching Stitch `Settings.html`.
class SettingsTileRow extends StatelessWidget {
  final IconData? icon;
  final String title;
  final String? subtitle;
  final Color? iconAccent;
  final Widget? trailing;
  final VoidCallback onTap;

  const SettingsTileRow({
    super.key,
    this.icon,
    required this.title,
    this.subtitle,
    this.iconAccent,
    this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTheme.bodyStyle(
                        context,
                        size: 14.5,
                        weight: FontWeight.w500,
                      ),
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: AppTheme.bodyStyle(
                          context,
                          size: 12,
                          color: AppTheme.dimText(context),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              trailing ??
                  Icon(
                    Icons.chevron_right_rounded,
                    color: AppTheme.dimText(context),
                    size: 19,
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tactile Vermilion hardware toggle row matching Stitch `Settings.html`.
class SettingsSwitchRow extends StatelessWidget {
  final IconData? icon;
  final String title;
  final String? subtitle;
  final Color? iconAccent;
  final bool value;
  final ValueChanged<bool> onChanged;

  const SettingsSwitchRow({
    super.key,
    this.icon,
    required this.title,
    this.subtitle,
    this.iconAccent,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onChanged(!value);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTheme.bodyStyle(
                        context,
                        size: 14.5,
                        weight: FontWeight.w500,
                      ),
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: AppTheme.bodyStyle(
                          context,
                          size: 12,
                          color: AppTheme.dimText(context),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              _StudioSwitch(
                value: value,
                onChanged: (next) {
                  HapticFeedback.selectionClick();
                  onChanged(next);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Custom hardware-inspired pill toggle switch from Stitch `Settings.html`.
class _StudioSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const _StudioSwitch({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final primary = AppTheme.primary(context);

    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOut,
        width: 48,
        height: 28,
        padding: const EdgeInsets.all(2.5),
        decoration: BoxDecoration(
          color: value ? primary : AppTheme.surfaceHighest(context),
          borderRadius: BorderRadius.circular(999),
          border: value
              ? null
              : Border.all(color: AppTheme.hairline(context), width: 1),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 110),
          curve: Curves.easeOut,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: value ? 23 : 21,
            height: value ? 23 : 21,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: value
                  ? AppTheme.surfaceLowest(context)
                  : AppTheme.dimText(context),
            ),
          ),
        ),
      ),
    );
  }
}
