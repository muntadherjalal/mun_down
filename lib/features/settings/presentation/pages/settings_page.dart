import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../../core/themes/app_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../main.dart';
import '../widgets/widgets.dart';

/// Apple Music × iOS 26 Liquid Glass Settings screen matching our approved
/// visual showcase: top glossy MunDown hero card with Logo #3, 3 iOS theme
/// tiles, and grouped vivid-badge preferences.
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
                size: 13.5,
                color: Colors.white,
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
          style: AppTheme.displayStyle(dialogCtx, size: 20),
        ),
        content: Text(
          'Removes temporary files and browser cookies while keeping your downloaded Library intact.',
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
                size: 14,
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
              const CyberPageHeader(title: 'Settings'),
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 122),
                  children: [
                    // Glossy MunDown Hero Card with Logo #3
                    GlassCard(
                      borderRadius: 24,
                      accentColor: AppTheme.roseCrimson,
                      premium: true,
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          const MunDownLogoMark(size: 54),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'MunDown',
                                  style: AppTheme.displayStyle(
                                    context,
                                    size: 19,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'v2.2 • Liquid Glass Engine',
                                  style: AppTheme.bodyStyle(
                                    context,
                                    size: 13,
                                    color: AppTheme.dimText(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),

                    // 3 iOS Theme Preview Cards
                    ThemeModePicker(
                      currentMode: currentMode,
                      onChanged: (mode) => appState?.setThemeMode(mode),
                    ),
                    const SizedBox(height: 24),

                    // Grouped Apple-Style Preferences
                    SettingsGroupCard(
                      children: [
                        SettingsSwitchRow(
                          icon: CupertinoIcons.rectangle_on_rectangle,
                          iconAccent: AppTheme.badgeCrimson,
                          title: 'Picture-in-Picture',
                          subtitle: 'Continue playback in background',
                          value: _pipEnabled,
                          onChanged: _togglePip,
                        ),
                        SettingsSwitchRow(
                          icon: CupertinoIcons.wifi,
                          iconAccent: AppTheme.badgeBlue,
                          title: 'Wi-Fi Only',
                          subtitle: 'Pause downloads on cellular data',
                          value: _wifiOnly,
                          onChanged: (v) async {
                            setState(() => _wifiOnly = v);
                            final prefs = await SharedPreferences.getInstance();
                            await prefs.setBool('wifi_only', v);
                          },
                        ),
                        SettingsSwitchRow(
                          icon: CupertinoIcons.doc_on_clipboard_fill,
                          iconAccent: AppTheme.badgeGreen,
                          title: 'Auto-Paste Link',
                          subtitle: 'Detect links from clipboard',
                          value: _autoPasteUrl,
                          onChanged: (v) async {
                            setState(() => _autoPasteUrl = v);
                            final prefs = await SharedPreferences.getInstance();
                            await prefs.setBool('auto_paste', v);
                          },
                        ),
                        SettingsSwitchRow(
                          icon: CupertinoIcons.list_bullet,
                          iconAccent: AppTheme.badgeIndigo,
                          title: 'Compact Library',
                          subtitle: 'Show denser rows in list mode',
                          value: _compactList,
                          onChanged: (v) async {
                            setState(() => _compactList = v);
                            final prefs = await SharedPreferences.getInstance();
                            await prefs.setBool('compact_list', v);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Storage & Cache
                    SettingsGroupCard(
                      children: [
                        SettingsTileRow(
                          icon: CupertinoIcons.trash_fill,
                          iconAccent: AppTheme.badgeOrange,
                          title: 'Clear Cache',
                          subtitle: 'Temporary files & cookies',
                          trailing: Text(
                            _cacheSize,
                            style: AppTheme.monoStyle(
                              context,
                              size: 13,
                              color: AppTheme.dimText(context),
                            ),
                          ),
                          onTap: () => _showClearCacheDialog(context),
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
