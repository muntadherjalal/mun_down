import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../../core/themes/app_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../main.dart';
import '../widgets/widgets.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  String _cacheSize = 'Calculating...';

  bool _autoPasteUrl = true;
  bool _wifiOnly = false;
  bool _compactList = false;
  bool _pipEnabled = true;

  @override
  void initState() {
    super.initState();
    _calculateCache();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _pipEnabled = prefs.getBool('pip_enabled') ?? true;
        _autoPasteUrl = prefs.getBool('auto_paste') ?? true;
        _wifiOnly = prefs.getBool('wifi_only') ?? false;
        _compactList = prefs.getBool('compact_list') ?? false;
      });
    }
  }

  Future<void> _togglePip(bool value) async {
    setState(() => _pipEnabled = value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('pip_enabled', value);
  }

  Future<void> _calculateCache() async {
    try {
      final tempDir = await getTemporaryDirectory();
      int totalSize = 0;
      if (tempDir.existsSync()) {
        await for (final entity in tempDir.list(
          recursive: true,
          followLinks: false,
        )) {
          if (entity is File) {
            totalSize += await entity.length();
          }
        }
      }
      if (mounted) {
        setState(() {
          if (totalSize < 1024) {
            _cacheSize = '$totalSize B';
          } else if (totalSize < 1024 * 1024) {
            _cacheSize = '${(totalSize / 1024).toStringAsFixed(1)} KB';
          } else {
            _cacheSize = '${(totalSize / (1024 * 1024)).toStringAsFixed(1)} MB';
          }
        });
      }
    } catch (_) {
      if (mounted) setState(() => _cacheSize = 'Unknown');
    }
  }

  Future<void> _clearCache() async {
    try {
      final tempDir = await getTemporaryDirectory();
      if (tempDir.existsSync()) {
        await for (final entity in tempDir.list(
          recursive: true,
          followLinks: false,
        )) {
          if (entity is File) {
            await entity.delete();
          }
        }
      }
      try {
        await WebViewCookieManager().clearCookies();
      } catch (_) {}
      await _calculateCache();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(
                  Icons.check_circle_rounded,
                  color: AppTheme.accentCyan(context),
                  size: 18,
                ),
                const SizedBox(width: 10),
                Text(
                  'Cache cleared successfully',
                  style: TextStyle(
                    color: AppTheme.onSurface(context),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        );
      }
    } catch (_) {}
  }

  void _showClearCacheDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.neonCyan.withAlpha(28),
              ),
              child: Icon(
                Icons.cleaning_services_rounded,
                color: AppTheme.accentCyan(dialogCtx),
                size: 19,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Clear Cache',
              style: TextStyle(
                color: AppTheme.onSurface(dialogCtx),
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        content: Text(
          'This will remove all temporary files and WebView cookies.',
          style: TextStyle(
            color: AppTheme.dimText(dialogCtx),
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: Text(
              'Cancel',
              style: TextStyle(color: AppTheme.dimText(dialogCtx)),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogCtx);
              _clearCache();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accentCyan(dialogCtx),
              foregroundColor: AppTheme.kOnGradient,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(11),
              ),
            ),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = MunDownApp.of(context);
    final currentMode = appState?.themeMode ?? ThemeMode.system;

    return Scaffold(
      body: AmbientBackground(
        child: SafeArea(
          child: Column(
            children: [
              const CyberPageHeader(
                icon: Icons.tune_rounded,
                title: 'Settings',
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                  children: [
                    // Visual Theme Mode Picker
                    const SettingsSectionLabel(title: 'Appearance'),
                    ThemeModePicker(
                      currentMode: currentMode,
                      onChanged: (mode) => appState?.setThemeMode(mode),
                    ),
                    const SizedBox(height: 14),
                    SettingsGroupCard(
                      children: [
                        SettingsSwitchRow(
                          icon: Icons.picture_in_picture_alt_rounded,
                          title: 'Picture-in-Picture (PiP)',
                          subtitle: 'Continue playing video in background',
                          iconAccent: AppTheme.accentCyan(context),
                          value: _pipEnabled,
                          onChanged: _togglePip,
                        ),
                        SettingsSwitchRow(
                          icon: Icons.view_headline_rounded,
                          title: 'Compact List View',
                          subtitle: 'Use smaller items in Library',
                          value: _compactList,
                          onChanged: (v) async {
                            setState(() => _compactList = v);
                            final prefs = await SharedPreferences.getInstance();
                            await prefs.setBool('compact_list', v);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // General
                    const SettingsSectionLabel(title: 'General'),
                    SettingsGroupCard(
                      children: [
                        SettingsSwitchRow(
                          icon: Icons.content_paste_rounded,
                          title: 'Auto-paste URL',
                          subtitle: 'Detect links from clipboard on startup',
                          iconAccent: AppTheme.accentCyan(context),
                          value: _autoPasteUrl,
                          onChanged: (v) async {
                            setState(() => _autoPasteUrl = v);
                            final prefs = await SharedPreferences.getInstance();
                            await prefs.setBool('auto_paste', v);
                          },
                        ),
                        SettingsSwitchRow(
                          icon: Icons.wifi_rounded,
                          title: 'WiFi Only Downloads',
                          subtitle: 'Pause downloads on cellular data',
                          value: _wifiOnly,
                          onChanged: (v) async {
                            setState(() => _wifiOnly = v);
                            final prefs = await SharedPreferences.getInstance();
                            await prefs.setBool('wifi_only', v);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Cache & Data
                    const SettingsSectionLabel(title: 'Cache & Data'),
                    SettingsGroupCard(
                      children: [
                        SettingsTileRow(
                          icon: Icons.cleaning_services_outlined,
                          title: 'Clear Cache',
                          subtitle: 'Temporary files & browser cookies',
                          iconAccent: AppTheme.kWarningAmber,
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.kWarningAmber.withAlpha(26),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: AppTheme.kWarningAmber.withAlpha(80),
                              ),
                            ),
                            child: Text(
                              _cacheSize,
                              style: const TextStyle(
                                color: AppTheme.kWarningAmber,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          onTap: () => _showClearCacheDialog(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // About
                    const SettingsSectionLabel(title: 'About'),
                    GlassCard(
                      accentColor: AppTheme.neonPurple,
                      borderAlpha: 0.25,
                      padding: const EdgeInsets.all(16),
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              gradient: AppTheme.brandGradient,
                              boxShadow: AppTheme.neonGlow(
                                AppTheme.neonPurple,
                                intensity: 0.65,
                              ),
                            ),
                            child: const Icon(
                              Icons.bolt_rounded,
                              color: AppTheme.kOnGradient,
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'MunDown',
                                  style: TextStyle(
                                    color: AppTheme.onSurface(context),
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Fast local video & audio downloader',
                                  style: TextStyle(
                                    color: AppTheme.dimText(context),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.neonCyan.withAlpha(24),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: AppTheme.accentCyan(context)
                                    .withAlpha(80),
                              ),
                            ),
                            child: Text(
                              'v1.5.0',
                              style: TextStyle(
                                color: AppTheme.accentCyan(context),
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SettingsGroupCard(
                      children: [
                        SettingsTileRow(
                          icon: Icons.code_rounded,
                          title: 'Source Code',
                          subtitle: 'github.com/MunDown',
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Not implemented in MVP',
                                  style: TextStyle(
                                    color: AppTheme.accentPurple(context),
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        SettingsTileRow(
                          icon: Icons.star_rounded,
                          title: 'Rate App',
                          subtitle: 'Love MunDown? Let us know!',
                          iconAccent: AppTheme.accentCyan(context),
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Thank you for using MunDown!',
                                  style: TextStyle(
                                    color: AppTheme.accentCyan(context),
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
