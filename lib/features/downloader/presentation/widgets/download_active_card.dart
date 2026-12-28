import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as lg;

import '../../../../core/themes/app_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/download_entity.dart';

/// Apple Music Now-Playing inspired GPU Liquid Glass Hero Download view:
/// - Premium optical-refraction `GlassCard` hosting the glowing 16:9 artwork
///   and luminous Rose-Crimson progress bar
/// - Separate floating GPU `GlassButton.custom` Pause/Resume & Cancel pills
///   below so both the card AND buttons get unclipped jelly spring physics!
class DownloadActiveCard extends StatelessWidget {
  final DownloadEntity entity;
  final bool isPaused;
  final VoidCallback onPrimaryAction;
  final VoidCallback onCancel;

  const DownloadActiveCard({
    super.key,
    required this.entity,
    required this.isPaused,
    required this.onPrimaryAction,
    required this.onCancel,
  });

  String _formatBytes(int bytes) {
    if (bytes <= 0) return '—';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDark(context);
    final pct = (entity.progress * 100).clamp(0, 100).round();
    final accent =
        isPaused ? AppTheme.warning(context) : AppTheme.primary(context);
    final title = entity.title.isNotEmpty
        ? entity.title
        : (isPaused ? 'Paused Download' : 'Downloading Media');

    return ListView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 122),
      children: [
        GlassCard(
          borderRadius: 28,
          accentColor: accent,
          premium: true,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Rounded 16:9 Artwork with Ambient Crimson Glow
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: accent.withAlpha(dark ? 110 : 60),
                      blurRadius: 32,
                      spreadRadius: -6,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: _ArtworkFrame(
                      thumbnailUrl: entity.thumbnailUrl,
                      accentColor: accent,
                      fallbackIcon: isPaused
                          ? CupertinoIcons.pause_fill
                          : CupertinoIcons.music_note_2,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.titleStyle(
                  context,
                  size: 18,
                  weight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${isPaused ? 'Paused' : 'HD Media'} • ${_formatBytes(entity.receivedBytes)} / ${_formatBytes(entity.totalBytes)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.monoStyle(
                  context,
                  size: 13,
                  color: AppTheme.dimText(context),
                ),
              ),
              const SizedBox(height: 16),

              // Luminous Crimson Progress Bar + Percentage
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 7,
                      decoration: BoxDecoration(
                        color: dark
                            ? Colors.white.withAlpha(30)
                            : Colors.black.withAlpha(18),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: LayoutBuilder(
                        builder: (context, constraints) => Align(
                          alignment: Alignment.centerLeft,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            curve: const Cubic(0.25, 1, 0.5, 1),
                            width: constraints.maxWidth *
                                entity.progress.clamp(0.03, 1.0),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(999),
                              gradient: LinearGradient(
                                colors: isPaused
                                    ? [
                                        AppTheme.warning(context),
                                        const Color(0xFFFFB84D),
                                      ]
                                    : const [
                                        AppTheme.roseCrimson,
                                        AppTheme.roseCrimsonBright,
                                      ],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: accent.withAlpha(155),
                                  blurRadius: 12,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '$pct%',
                    style: AppTheme.monoStyle(
                      context,
                      size: 14,
                      weight: FontWeight.w600,
                      color: AppTheme.onSurface(context),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ).animate().fadeIn(duration: 280.ms).scale(
              begin: const Offset(0.98, 0.98),
              end: const Offset(1, 1),
              curve: Curves.easeOutCubic,
            ),
        const SizedBox(height: 14),

        // Floating GPU Liquid Glass Pill Controls (unclipped spring physics!)
        Row(
          children: [
            Expanded(
              child: lg.GlassButton.custom(
                onTap: () {
                  HapticFeedback.lightImpact();
                  onPrimaryAction();
                },
                useOwnLayer: true,
                quality: lg.GlassQuality.premium,
                height: 52,
                shape: const lg.LiquidRoundedSuperellipse(borderRadius: 999),
                glowColor: accent.withAlpha(110),
                settings: lg.LiquidGlassSettings(
                  thickness: 22,
                  blur: 14,
                  glassColor: isPaused
                      ? accent.withAlpha(dark ? 85 : 215)
                      : (dark
                          ? Colors.white.withAlpha(24)
                          : Colors.white.withAlpha(190)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isPaused
                          ? CupertinoIcons.play_fill
                          : CupertinoIcons.pause_fill,
                      size: 18,
                      color: isPaused
                          ? Colors.white
                          : AppTheme.onSurface(context),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isPaused ? 'Resume' : 'Pause',
                      style: AppTheme.titleStyle(
                        context,
                        size: 15,
                        weight: FontWeight.w600,
                        color: isPaused
                            ? Colors.white
                            : AppTheme.onSurface(context),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: lg.GlassButton.custom(
                onTap: () {
                  HapticFeedback.lightImpact();
                  onCancel();
                },
                useOwnLayer: true,
                quality: lg.GlassQuality.premium,
                height: 52,
                shape: const lg.LiquidRoundedSuperellipse(borderRadius: 999),
                glowColor: AppTheme.error(context).withAlpha(90),
                settings: lg.LiquidGlassSettings(
                  thickness: 22,
                  blur: 14,
                  glassColor: dark
                      ? Colors.white.withAlpha(20)
                      : Colors.white.withAlpha(185),
                ),
                child: Center(
                  child: Text(
                    'Cancel',
                    style: AppTheme.titleStyle(
                      context,
                      size: 15,
                      weight: FontWeight.w600,
                      color: AppTheme.onSurface(context),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ArtworkFrame extends StatelessWidget {
  final String? thumbnailUrl;
  final Color accentColor;
  final IconData fallbackIcon;

  const _ArtworkFrame({
    required this.thumbnailUrl,
    required this.accentColor,
    required this.fallbackIcon,
  });

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accentColor.withAlpha(135),
            const Color(0xFF281224),
          ],
        ),
      ),
      child: Center(
        child: Icon(
          fallbackIcon,
          color: Colors.white.withAlpha(225),
          size: 44,
        ),
      ),
    );

    if (thumbnailUrl == null || thumbnailUrl!.isEmpty) return fallback;

    return Image.network(
      thumbnailUrl!,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => fallback,
    );
  }
}
