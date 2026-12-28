import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as lg;

import '../../../../core/themes/app_theme.dart';
import '../../../../core/widgets/glass_card.dart';

class SettingsSectionLabel extends StatelessWidget {
  final String title;

  const SettingsSectionLabel({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 6, bottom: 10, top: 6),
      child: Text(
        title,
        style: AppTheme.titleStyle(
          context,
          size: 13.5,
          weight: FontWeight.w600,
          color: AppTheme.dimText(context),
        ),
      ),
    );
  }
}

/// Apple iOS 26 inset-grouped section hosting real GPU `GlassSwitch` toggles
/// (`solid: true` so inner Liquid Glass switches keep full unclipped jump physics).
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
          Divider(
            height: 1,
            indent: 62,
            endIndent: 16,
            color: AppTheme.hairline(context),
          ),
        );
      }
    }

    return GlassCard(
      borderRadius: 24,
      solid: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: separated,
      ),
    );
  }
}

/// Apple iOS-style preference row with vivid squircle icon square.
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
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          child: Row(
            children: [
              if (icon != null) ...[
                _AppleIconSquare(
                  icon: icon!,
                  color: iconAccent ?? AppTheme.primary(context),
                ),
                const SizedBox(width: 14),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTheme.titleStyle(
                        context,
                        size: 15.5,
                        weight: FontWeight.w500,
                      ),
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: AppTheme.bodyStyle(
                          context,
                          size: 12.5,
                          color: AppTheme.dimText(context),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              trailing ??
                  Icon(
                    CupertinoIcons.chevron_right,
                    color: AppTheme.dimText(context),
                    size: 16,
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Apple iOS 26 preference toggle row using genuine `liquid_glass_widgets`
/// `GlassSwitch` with Apple's signature spring jump physics.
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
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              if (icon != null) ...[
                _AppleIconSquare(
                  icon: icon!,
                  color: iconAccent ?? AppTheme.primary(context),
                ),
                const SizedBox(width: 14),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTheme.titleStyle(
                        context,
                        size: 15.5,
                        weight: FontWeight.w500,
                      ),
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: AppTheme.bodyStyle(
                          context,
                          size: 12.5,
                          color: AppTheme.dimText(context),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              lg.GlassSwitch(
                value: value,
                onChanged: (next) {
                  HapticFeedback.selectionClick();
                  onChanged(next);
                },
                activeColor: AppTheme.primary(context),
                useOwnLayer: true,
                quality: lg.GlassQuality.premium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AppleIconSquare extends StatelessWidget {
  final IconData icon;
  final Color color;

  const _AppleIconSquare({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      decoration: ShapeDecoration(
        color: color,
        shape: ContinuousRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        shadows: [
          BoxShadow(
            color: color.withAlpha(85),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Icon(icon, color: Colors.white, size: 18),
    );
  }
}
