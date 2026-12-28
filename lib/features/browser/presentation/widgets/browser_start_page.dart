import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as lg;

import '../../../../core/themes/app_theme.dart';
import '../../../../core/widgets/widgets.dart';

/// Apple Music × iOS 26 Liquid Glass Browser Start screen powered by genuine
/// Impeller GPU fragment shaders (`AdaptiveGlass` + `GlassButton.custom`) and
/// silky iOS spring scroll physics.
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
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 122),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Genuine GPU Liquid Glass Search Pill + Tactile Paste Chip
            Row(
              children: [
                Expanded(
                  child: lg.AdaptiveGlass(
                    shape: const lg.LiquidRoundedSuperellipse(borderRadius: 999),
                    quality: lg.GlassQuality.premium,
                    useOwnLayer: true,
                    settings: lg.LiquidGlassSettings(
                      thickness: 22,
                      blur: 14,
                      glassColor: _focused
                          ? primary.withAlpha(dark ? 32 : 20)
                          : (dark
                              ? Colors.white.withAlpha(20)
                              : Colors.white.withAlpha(185)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 12, 4),
                      child: Row(
                        children: [
                          Icon(
                            CupertinoIcons.search,
                            size: 19,
                            color: _focused
                                ? primary
                                : AppTheme.dimText(context),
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
                                    const EdgeInsets.symmetric(vertical: 11),
                              ),
                              textInputAction: TextInputAction.go,
                              onSubmitted: widget.onNavigate,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                lg.GlassButton.custom(
                  onTap: _pasteFromClipboard,
                  useOwnLayer: true,
                  quality: lg.GlassQuality.premium,
                  height: 48,
                  width: 82,
                  shape: const lg.LiquidRoundedSuperellipse(borderRadius: 999),
                  glowColor: primary.withAlpha(110),
                  settings: lg.LiquidGlassSettings(
                    thickness: 22,
                    blur: 12,
                    glassColor: primary.withAlpha(dark ? 75 : 210),
                  ),
                  child: Center(
                    child: Text(
                      'Paste',
                      style: AppTheme.titleStyle(
                        context,
                        size: 14,
                        weight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            )
                .animate()
                .fadeIn(duration: 280.ms)
                .slideY(begin: 0.06, end: 0, curve: Curves.easeOutCubic),
            const SizedBox(height: 24),

            // 2x2 Brand-Backlit GPU Liquid Glass Squircle Grid
            Row(
              children: [
                Expanded(
                  child: _LiquidPlatformTile(
                    icon: CupertinoIcons.play_fill,
                    label: 'YouTube',
                    brandColor: AppTheme.kBrandYouTube,
                    badgeColors: const [Color(0xFFFF1E3C), Color(0xFFD90429)],
                    onTap: () => widget.onNavigate('https://m.youtube.com'),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: _LiquidPlatformTile(
                    icon: CupertinoIcons.music_note_2,
                    label: 'TikTok',
                    brandColor: AppTheme.kBrandTikTok,
                    badgeColors: const [Color(0xFF1A1E26), Color(0xFF0E2C30)],
                    iconColor: AppTheme.kBrandTikTok,
                    onTap: () => widget.onNavigate('https://www.tiktok.com'),
                  ),
                ),
              ],
            )
                .animate(delay: 70.ms)
                .fadeIn(duration: 320.ms)
                .slideY(begin: 0.08, end: 0, curve: Curves.easeOutCubic),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _LiquidPlatformTile(
                    icon: CupertinoIcons.camera_fill,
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
                    icon: CupertinoIcons.cloud_fill,
                    label: 'SoundCloud',
                    brandColor: AppTheme.kBrandSoundCloud,
                    badgeColors: const [Color(0xFFFF7A00), Color(0xFFFF3D00)],
                    onTap: () =>
                        widget.onNavigate('https://m.soundcloud.com'),
                  ),
                ),
              ],
            )
                .animate(delay: 140.ms)
                .fadeIn(duration: 320.ms)
                .slideY(begin: 0.08, end: 0, curve: Curves.easeOutCubic),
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
        premium: true,
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned(
              bottom: -36,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  width: 118,
                  height: 92,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        brandColor.withAlpha(dark ? 110 : 52),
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
                    width: 58,
                    height: 58,
                    decoration: ShapeDecoration(
                      shape: ContinuousRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                        side: BorderSide(
                          color: Colors.white.withAlpha(80),
                          width: 1,
                        ),
                      ),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: badgeColors,
                      ),
                      shadows: [
                        BoxShadow(
                          color: brandColor.withAlpha(dark ? 120 : 75),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Icon(
                      icon,
                      color: iconColor ?? Colors.white,
                      size: 28,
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
