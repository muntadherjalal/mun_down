import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/themes/app_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/download_entity.dart';

/// Apple Music Now-Playing inspired Liquid Glass Hero Download Card matching
/// our approved iOS 26 showcase:
/// - Rounded 16:9 artwork casting a warm ambient crimson-plum glow behind it
/// - Clean Apple title & tabular subtitle (`1080p HD • 32.4 / 48.0 MB`)
/// - Luminous Rose-Crimson progress bar with right-aligned percentage (`68%`)
/// - Twin frosted Liquid Glass pill buttons (`Pause`/`Resume` & `Cancel`)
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
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 118),
      children: [
        GlassCard(
          borderRadius: 28,
          accentColor: accent,
          borderAlpha: dark ? 0.24 : 0.16,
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
                      color: accent.withAlpha(dark ? 95 : 55),
                      blurRadius: 30,
                      spreadRadius: -6,
                      offset: const Offset(0, 10),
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
                          ? Icons.pause_rounded
                          : Icons.music_video_rounded,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Title & Quality/Size Subtitle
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
                            ? Colors.white.withAlpha(28)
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
                                  color: accent.withAlpha(140),
                                  blurRadius: 10,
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
                      size: 13.5,
                      weight: FontWeight.w600,
                      color: AppTheme.onSurface(context),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Twin Frosted Liquid Glass Pill Controls
              Row(
                children: [
                  Expanded(
                    child: _LiquidPillAction(
                      icon: isPaused
                          ? Icons.play_arrow_rounded
                          : Icons.pause_rounded,
                      label: isPaused ? 'Resume' : 'Pause',
                      emphasized: isPaused,
                      onTap: onPrimaryAction,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _LiquidPillAction(
                      label: 'Cancel',
                      onTap: onCancel,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LiquidPillAction extends StatelessWidget {
  final IconData? icon;
  final String label;
  final bool emphasized;
  final VoidCallback onTap;

  const _LiquidPillAction({
    this.icon,
    required this.label,
    this.emphasized = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDark(context);

    return Material(
      color: emphasized
          ? AppTheme.primary(context)
          : (dark
              ? Colors.white.withAlpha(24)
              : Colors.black.withAlpha(14)),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: () {
          HapticFeedback.lightImpact();
          onTap();
        },
        child: Container(
          height: 46,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: emphasized
                  ? Colors.white.withAlpha(55)
                  : (dark
                      ? Colors.white.withAlpha(42)
                      : Colors.black.withAlpha(18)),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 19,
                  color: emphasized ? Colors.white : AppTheme.onSurface(context),
                ),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: AppTheme.titleStyle(
                  context,
                  size: 14.5,
                  weight: FontWeight.w600,
                  color: emphasized ? Colors.white : AppTheme.onSurface(context),
                ),
              ),
            ],
          ),
        ),
      ),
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
            accentColor.withAlpha(120),
            const Color(0xFF281224),
          ],
        ),
      ),
      child: Center(
        child: Icon(
          fallbackIcon,
          color: Colors.white.withAlpha(220),
          size: 46,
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
