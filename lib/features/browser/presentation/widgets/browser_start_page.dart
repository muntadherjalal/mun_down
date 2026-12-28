import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/themes/app_theme.dart';
import '../../../../core/widgets/widgets.dart';

/// Apple Music × iOS 26 Liquid Glass Browser Start screen matching our approved
/// visual showcase: frosted search pill with Paste chip + 2x2 brand-backlit
/// Liquid Glass squircle tiles.
class BrowserStartPage extends StatefulWidget {
  final TextEditingController urlBarController;
  final ValueChanged<String> onNavigate;

  const BrowserStartPage({
    super.key,
    required this.urlBarController,
    required this.onNavigate,
  });

  @override
  State<BrowserStartPage> createState() => _BrowserStartPageState();
}

class _BrowserStartPageState extends State<BrowserStartPage> {
  final FocusNode _focusNode = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    if (mounted) setState(() => _focused = _focusNode.hasFocus);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _pasteFromClipboard() async {
    HapticFeedback.lightImpact();
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim();
    if (text != null && text.isNotEmpty) {
      widget.urlBarController.text = text;
      widget.onNavigate(text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDark(context);
    final primary = AppTheme.primary(context);

    return AmbientBackground(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 118),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Frosted Liquid Glass Search Pill
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.fromLTRB(16, 6, 6, 6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: dark
                          ? [
                              Colors.white.withAlpha(28),
                              Colors.white.withAlpha(14),
                            ]
                          : [
                              Colors.white.withAlpha(240),
                              Colors.white.withAlpha(210),
                            ],
                    ),
                    border: Border.all(
                      color: _focused
                          ? primary.withAlpha(190)
                          : (dark
                              ? Colors.white.withAlpha(42)
                              : Colors.white.withAlpha(240)),
                      width: _focused ? 1.4 : 1.0,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.search_rounded,
                        size: 20,
                        color: AppTheme.dimText(context),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          focusNode: _focusNode,
                          controller: widget.urlBarController,
                          style: AppTheme.bodyStyle(context, size: 15),
                          decoration: InputDecoration(
                            filled: false,
                            isDense: true,
                            hintText: 'Search or paste link',
                            hintStyle: AppTheme.bodyStyle(
                              context,
                              size: 14.5,
                              color: AppTheme.dimText(context),
                            ),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 9),
                          ),
                          textInputAction: TextInputAction.go,
                          onSubmitted: widget.onNavigate,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Material(
                        color: dark
                            ? Colors.white.withAlpha(32)
                            : AppTheme.primary(context),
                        borderRadius: BorderRadius.circular(999),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(999),
                          onTap: _pasteFromClipboard,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 15,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: dark
                                    ? Colors.white.withAlpha(50)
                                    : Colors.transparent,
                              ),
                            ),
                            child: Text(
                              'Paste',
                              style: AppTheme.titleStyle(
                                context,
                                size: 13,
                                weight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // 2x2 Brand-Backlit Liquid Glass Squircle Grid
            Row(
              children: [
                Expanded(
                  child: _LiquidPlatformTile(
                    icon: Icons.play_arrow_rounded,
                    label: 'YouTube',
                    brandColor: AppTheme.kBrandYouTube,
                    badgeColors: const [Color(0xFFFF1E3C), Color(0xFFD90429)],
                    onTap: () => widget.onNavigate('https://m.youtube.com'),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: _LiquidPlatformTile(
                    icon: Icons.music_note_rounded,
                    label: 'TikTok',
                    brandColor: AppTheme.kBrandTikTok,
                    badgeColors: const [Color(0xFF1A1E26), Color(0xFF0E2C30)],
                    iconColor: AppTheme.kBrandTikTok,
                    onTap: () => widget.onNavigate('https://www.tiktok.com'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _LiquidPlatformTile(
                    icon: Icons.photo_camera_rounded,
                    label: 'Instagram',
                    brandColor: AppTheme.kBrandInstagram,
                    badgeColors: const [
                      Color(0xFFF58529),
                      Color(0xFFDD2A7B),
                      Color(0xFF8134AF),
                    ],
                    onTap: () =>
                        widget.onNavigate('https://www.instagram.com'),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: _LiquidPlatformTile(
                    icon: Icons.cloud_rounded,
                    label: 'SoundCloud',
                    brandColor: AppTheme.kBrandSoundCloud,
                    badgeColors: const [Color(0xFFFF7A00), Color(0xFFFF3D00)],
                    onTap: () =>
                        widget.onNavigate('https://m.soundcloud.com'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LiquidPlatformTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color brandColor;
  final List<Color> badgeColors;
  final Color? iconColor;
  final VoidCallback onTap;

  const _LiquidPlatformTile({
    required this.icon,
    required this.label,
    required this.brandColor,
    required this.badgeColors,
    this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDark(context);

    return AspectRatio(
      aspectRatio: 1.0,
      child: GlassCard(
        borderRadius: 26,
        accentColor: brandColor,
        borderAlpha: dark ? 0.34 : 0.25,
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Soft bottom-center ambient brand glow behind the glass tile
            Positioned(
              bottom: -36,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  width: 110,
                  height: 85,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        brandColor.withAlpha(dark ? 95 : 46),
                        brandColor.withAlpha(0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: badgeColors,
                      ),
                      border: Border.all(
                        color: Colors.white.withAlpha(65),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: brandColor.withAlpha(dark ? 110 : 70),
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Icon(
                      icon,
                      color: iconColor ?? Colors.white,
                      size: 30,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.titleStyle(
                      context,
                      size: 15.5,
                      weight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
