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
  String _cacheSize = '—';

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
      if (mounted) setState(() => _cacheSize = '0 MB');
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
            content: Text(
              'Cache cleared',
              style: AppTheme.bodyStyle(
                context,
                size: 13,
                color: AppTheme.isDark(context)
                    ? AppTheme.darkOnSurface
                    : Colors.white,
              ),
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
        title: Text(
          'Clear Cache',
          style: AppTheme.displayStyle(dialogCtx, size: 18),
        ),
        content: Text(
          'Removes temporary files and WebView cookies without deleting your Media Vault.',
          style: AppTheme.bodyStyle(
            dialogCtx,
            size: 14,
            color: AppTheme.dimText(dialogCtx),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: Text(
              'Cancel',
              style: AppTheme.titleStyle(
                dialogCtx,
                size: 13.5,
                color: AppTheme.dimText(dialogCtx),
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogCtx);
              _clearCache();
            },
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
          bottom: false,
          child: Column(
            children: [
              CyberPageHeader(
                title: 'Settings',
                trailing: Text(
                  'STUDIO CONFIG',
                  style: AppTheme.monoStyle(
                    context,
                    size: 11,
                    color: AppTheme.dimText(context),
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
                  children: [
                    // 3-Card Visual Theme Selector
                    const SettingsSectionLabel(title: 'Appearance'),
                    ThemeModePicker(
                      currentMode: currentMode,
                      onChanged: (mode) => appState?.setThemeMode(mode),
                    ),
                    const SizedBox(height: 22),

                    // Playback & Interface
                    const SettingsSectionLabel(title: 'Playback & Interface'),
                    SettingsGroupCard(
                      children: [
                        SettingsSwitchRow(
                          title: 'Picture-in-Picture',
                          subtitle: 'Continue playback in background',
                          value: _pipEnabled,
                          onChanged: _togglePip,
                        ),
                        SettingsSwitchRow(
                          title: 'Compact List View',
                          subtitle: 'Use denser rows in Media Vault',
                          value: _compactList,
                          onChanged: (v) async {
                            setState(() => _compactList = v);
                            final prefs = await SharedPreferences.getInstance();
                            await prefs.setBool('compact_list', v);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),

                    // Capture & Storage
                    const SettingsSectionLabel(title: 'Capture & Storage'),
                    SettingsGroupCard(
                      children: [
                        SettingsSwitchRow(
                          title: 'Auto-paste URL',
                          subtitle: 'Read links from clipboard on launch',
                          value: _autoPasteUrl,
                          onChanged: (v) async {
                            setState(() => _autoPasteUrl = v);
                            final prefs = await SharedPreferences.getInstance();
                            await prefs.setBool('auto_paste', v);
                          },
                        ),
                        SettingsSwitchRow(
                          title: 'WiFi Only Downloads',
                          subtitle: 'Pause active streams on cellular',
                          value: _wifiOnly,
                          onChanged: (v) async {
                            setState(() => _wifiOnly = v);
                            final prefs = await SharedPreferences.getInstance();
                            await prefs.setBool('wifi_only', v);
                          },
                        ),
                        SettingsTileRow(
                          title: 'Clear Cache',
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.surface(context),
                              borderRadius: BorderRadius.circular(5),
                              border: Border.all(
                                color: AppTheme.hairline(context),
                              ),
                            ),
                            child: Text(
                              _cacheSize,
                              style: AppTheme.monoStyle(
                                context,
                                size: 11.5,
                                color: AppTheme.dimText(context),
                              ),
                            ),
                          ),
                          onTap: () => _showClearCacheDialog(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),

                    // Signature MunDown v2.0 Brand Card
                    GlassCard(
                      borderRadius: 16,
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          const MunDownLogoMark(size: 40),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'MunDown v2.0',
                                  style: AppTheme.displayStyle(
                                    context,
                                    size: 16,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'LOCAL-FIRST • ZERO TELEMETRY',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTheme.monoStyle(
                                    context,
                                    size: 10.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'BUILD 2026',
                            style: AppTheme.monoStyle(
                              context,
                              size: 11,
                              weight: FontWeight.w600,
                              color: AppTheme.primary(context),
                            ),
                          ),
                        ],
                      ),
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
