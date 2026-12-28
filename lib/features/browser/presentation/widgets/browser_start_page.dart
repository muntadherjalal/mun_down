import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/themes/app_theme.dart';
import '../../../../core/widgets/widgets.dart';

/// Editorial Browser Start screen faithfully built from Stitch `BrowserStart.html`.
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
    final primary = AppTheme.primary(context);

    return AmbientBackground(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Editorial Kicker + Headline
            Text(
              'STREAM BROWSER • V2.0',
              style: AppTheme.monoStyle(
                context,
                size: 11.5,
                weight: FontWeight.w600,
                color: primary,
                letterSpacing: 1.0,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Capture any stream,\nanywhere.',
              style: AppTheme.displayStyle(
                context,
                size: 30,
                weight: FontWeight.w700,
                letterSpacing: -0.8,
                height: 1.12,
              ),
            ),
            const SizedBox(height: 24),

            // Full-Pill Tactile Omnibar with integrated Vermilion Paste chip
            AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              padding: const EdgeInsets.fromLTRB(16, 5, 5, 5),
              decoration: BoxDecoration(
                color: AppTheme.surfaceLow(context),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: _focused ? primary : AppTheme.hairline(context),
                  width: _focused ? 1.4 : 1,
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
                      style: AppTheme.bodyStyle(context, size: 14.5),
                      decoration: InputDecoration(
                        filled: false,
                        isDense: true,
                        hintText: 'Paste URL or search web...',
                        hintStyle: AppTheme.bodyStyle(
                          context,
                          size: 14,
                          color: AppTheme.dimText(context),
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 10),
                      ),
                      textInputAction: TextInputAction.go,
                      onSubmitted: widget.onNavigate,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Material(
                    color: primary,
                    borderRadius: BorderRadius.circular(999),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: _pasteFromClipboard,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 9,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.content_paste_rounded,
                              size: 15,
                              color: AppTheme.onPrimary(context),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              'Paste',
                              style: AppTheme.titleStyle(
                                context,
                                size: 12.5,
                                weight: FontWeight.w700,
                                color: AppTheme.onPrimary(context),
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
            const SizedBox(height: 30),

            // Quick Launch Section Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'QUICK LAUNCH',
                  style: AppTheme.titleStyle(
                    context,
                    size: 11.5,
                    weight: FontWeight.w700,
                    color: AppTheme.dimText(context),
                    letterSpacing: 1.1,
                  ),
                ),
                Text(
                  '4 SOURCES',
                  style: AppTheme.monoStyle(
                    context,
                    size: 11,
                    color: AppTheme.dimText(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // 2x2 Sculptural Bento Tiles
            Row(
              children: [
                Expanded(
                  child: _BentoSourceTile(
                    icon: Icons.play_arrow_rounded,
                    iconColor: primary,
                    label: 'YouTube',
                    spec: '4K • HDR',
                    onTap: () => widget.onNavigate('https://m.youtube.com'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _BentoSourceTile(
                    icon: Icons.music_note_rounded,
                    label: 'TikTok',
                    spec: 'CLEAN • HD',
                    onTap: () => widget.onNavigate('https://www.tiktok.com'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _BentoSourceTile(
                    icon: Icons.photo_camera_outlined,
                    label: 'Instagram',
                    spec: 'REELS • MP4',
                    onTap: () =>
                        widget.onNavigate('https://www.instagram.com'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _BentoSourceTile(
                    icon: Icons.graphic_eq_rounded,
                    label: 'SoundCloud',
                    spec: '320K • M4A',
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

class _BentoSourceTile extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final String label;
  final String spec;
  final VoidCallback onTap;

  const _BentoSourceTile({
    required this.icon,
    this.iconColor,
    required this.label,
    required this.spec,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderRadius: 16,
      padding: const EdgeInsets.all(16),
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppTheme.surface(context),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.hairline(context)),
                ),
                child: Icon(
                  icon,
                  color: iconColor ?? AppTheme.onSurface(context),
                  size: 20,
                ),
              ),
              Icon(
                Icons.north_east_rounded,
                size: 16,
                color: AppTheme.dimText(context),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.titleStyle(context, size: 15.5),
          ),
          const SizedBox(height: 3),
          Text(
            spec,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.monoStyle(context, size: 11),
          ),
        ],
      ),
    );
  }
}
