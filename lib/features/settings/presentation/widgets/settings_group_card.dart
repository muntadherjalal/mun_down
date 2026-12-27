import 'package:flutter/material.dart';

import '../../../../core/themes/app_theme.dart';
import '../../../../core/widgets/glass_card.dart';

/// Section header label with subtle uppercase tracking.
class SettingsSectionLabel extends StatelessWidget {
  final String title;

  const SettingsSectionLabel({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 6, bottom: 8, top: 6),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          color: AppTheme.accentCyan(context),
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.4,
        ),
      ),
    );
  }
}

/// Grouped Cyber Glass container that inserts hairline dividers between rows.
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
            color: AppTheme.divider(context),
          ),
        );
      }
    }

    return GlassCard(
      borderRadius: 18,
      elevated: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: separated,
      ),
    );
  }
}

/// Tappable settings row with tinted Cyber Glass icon badge.
class SettingsTileRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color? iconAccent;
  final Widget? trailing;
  final VoidCallback onTap;

  const SettingsTileRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.iconAccent,
    this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final accent = iconAccent ?? AppTheme.accentPurple(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            children: [
              _SettingsIconBadge(icon: icon, accent: accent),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: AppTheme.onSurface(context),
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: AppTheme.dimText(context),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              trailing ??
                  Icon(
                    Icons.chevron_right_rounded,
                    color: AppTheme.dimText(context).withAlpha(130),
                    size: 20,
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Toggle switch settings row with tinted Cyber Glass icon badge.
class SettingsSwitchRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color? iconAccent;
  final bool value;
  final ValueChanged<bool> onChanged;

  const SettingsSwitchRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.iconAccent,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final accent = iconAccent ?? AppTheme.accentPurple(context);
    final cyan = AppTheme.accentCyan(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => onChanged(!value),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              _SettingsIconBadge(icon: icon, accent: accent),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: AppTheme.onSurface(context),
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: AppTheme.dimText(context),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: value,
                onChanged: onChanged,
                activeThumbColor: cyan,
                activeTrackColor: cyan.withAlpha(75),
                inactiveThumbColor: AppTheme.dimText(context),
                inactiveTrackColor: AppTheme.glassTint(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsIconBadge extends StatelessWidget {
  final IconData icon;
  final Color accent;

  const _SettingsIconBadge({required this.icon, required this.accent});

  @override
  Widget build(BuildContext context) {
    final isDark = AppTheme.isDark(context);
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(11),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accent.withAlpha(isDark ? 50 : 32),
            accent.withAlpha(isDark ? 20 : 14),
          ],
        ),
        border: Border.all(
          color: accent.withAlpha(isDark ? 80 : 65),
          width: 0.9,
        ),
      ),
      child: Icon(icon, color: accent, size: 19),
    );
  }
}
