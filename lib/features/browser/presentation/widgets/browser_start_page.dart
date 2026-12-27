import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/themes/app_theme.dart';
import '../../../../core/widgets/widgets.dart';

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
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim();
    if (text != null && text.isNotEmpty) {
      widget.urlBarController.text = text;
      widget.onNavigate(text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppTheme.isDark(context);

    return AmbientBackground(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Subtle neon badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.neonPurple.withAlpha(isDark ? 45 : 22),
                      AppTheme.neonCyan.withAlpha(isDark ? 36 : 20),
                    ],
                  ),
                  border: Border.all(
                    color: AppTheme.accentCyan(context).withAlpha(75),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.bolt_rounded,
                      size: 14,
                      color: AppTheme.accentCyan(context),
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        'SMART MEDIA EXTRACTOR',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppTheme.accentCyan(context),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Hero title
              Text(
                'What do you want to',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppTheme.onSurface(context),
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                  height: 1.15,
                ),
              ),
              ShaderMask(
                shaderCallback: (rect) =>
                    AppTheme.vibrantGradient.createShader(rect),
                child: const Text(
                  'download today?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppTheme.kOnGradient,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                    height: 1.2,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Search the web or paste any video URL',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppTheme.dimText(context),
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 24),

              // Cyber Glass Omnibar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  decoration: BoxDecoration(
                    color: AppTheme.surface(context),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _focused
                          ? AppTheme.accentCyan(context)
                          : AppTheme.accentCyan(context).withAlpha(isDark ? 90 : 75),
                      width: _focused ? 1.5 : 1.1,
                    ),
                    boxShadow: AppTheme.cardShadow(
                      context,
                      accentGlow: AppTheme.neonCyan,
                      glowAlpha: _focused ? 0.24 : 0.12,
                    ),
                  ),
                  child: Row(
                    children: [
                      const SizedBox(width: 14),
                      Icon(
                        Icons.search_rounded,
                        color: AppTheme.accentCyan(context),
                        size: 21,
                      ),
                      Expanded(
                        child: TextField(
                          focusNode: _focusNode,
                          controller: widget.urlBarController,
                          decoration: InputDecoration(
                            filled: false,
                            hintText: 'Search or enter URL...',
                            hintStyle: TextStyle(
                              color: AppTheme.dimText(context),
                              fontSize: 14.5,
                            ),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 15,
                            ),
                          ),
                          style: TextStyle(
                            color: AppTheme.onSurface(context),
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                          textInputAction: TextInputAction.go,
                          onSubmitted: widget.onNavigate,
                        ),
                      ),
                      Tooltip(
                        message: 'Paste & Go',
                        child: InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: _pasteFromClipboard,
                          child: Container(
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.neonPurple
                                  .withAlpha(isDark ? 40 : 22),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: AppTheme.accentPurple(context)
                                    .withAlpha(70),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.content_paste_go_rounded,
                                  size: 15,
                                  color: AppTheme.accentPurple(context),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Paste',
                                  style: TextStyle(
                                    color: AppTheme.accentPurple(context),
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 28),

              // Quick launch label
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Row(
                  children: [
                    Text(
                      'QUICK LAUNCH',
                      style: TextStyle(
                        color: AppTheme.dimText(context),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.4,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        height: 1,
                        color: AppTheme.divider(context),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // 2x2 Bento Grid
              Row(
                children: [
                  Expanded(
                    child: _PlatformBentoCard(
                      icon: Icons.play_arrow_rounded,
                      label: 'YouTube',
                      subtitle: 'HD Videos & Music',
                      brandColor: AppTheme.kBrandYouTube,
                      onTap: () => widget.onNavigate('https://m.youtube.com'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _PlatformBentoCard(
                      icon: Icons.music_note_rounded,
                      label: 'TikTok',
                      subtitle: 'Short Videos',
                      brandColor: AppTheme.accentCyan(context),
                      onTap: () => widget.onNavigate('https://www.tiktok.com'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _PlatformBentoCard(
                      icon: Icons.camera_alt_rounded,
                      label: 'Instagram',
                      subtitle: 'Reels & Clips',
                      brandColor: AppTheme.kBrandInstagram,
                      onTap: () =>
                          widget.onNavigate('https://www.instagram.com'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _PlatformBentoCard(
                      icon: Icons.graphic_eq_rounded,
                      label: 'SoundCloud',
                      subtitle: 'Audio & Tracks',
                      brandColor: AppTheme.kBrandSoundCloud,
                      onTap: () =>
                          widget.onNavigate('https://m.soundcloud.com'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlatformBentoCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color brandColor;
  final VoidCallback onTap;

  const _PlatformBentoCard({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.brandColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppTheme.isDark(context);

    return GlassCard(
      borderRadius: 18,
      accentColor: brandColor,
      borderAlpha: isDark ? 0.28 : 0.22,
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  brandColor.withAlpha(isDark ? 65 : 40),
                  brandColor.withAlpha(isDark ? 26 : 16),
                ],
              ),
              border: Border.all(
                color: brandColor.withAlpha(isDark ? 110 : 80),
                width: 1,
              ),
            ),
            child: Icon(icon, color: brandColor, size: 22),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppTheme.onSurface(context),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.1,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppTheme.dimText(context),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
