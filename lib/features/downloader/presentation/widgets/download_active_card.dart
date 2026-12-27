import 'package:flutter/material.dart';

import '../../../../core/themes/app_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/download_entity.dart';

/// Hero Cyber Glass progress card for active and paused downloads,
/// featuring a circular [NeonArcPainter] gauge and crisp action controls.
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
    final pct = (entity.progress * 100).clamp(0, 100).round();
    final accent = isPaused ? AppTheme.kWarningAmber : AppTheme.neonCyan;
    final displayAccent =
        isPaused ? AppTheme.kWarningAmber : AppTheme.accentCyan(context);
    final title = entity.title.isNotEmpty
        ? entity.title
        : (isPaused ? 'Paused Download' : 'Downloading Media…');

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
      children: [
        GlassCard(
          accentColor: accent,
          borderAlpha: 0.34,
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Top media row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _MediaThumb(
                    thumbnailUrl: entity.thumbnailUrl,
                    accentColor: accent,
                    fallbackIcon: isPaused
                        ? Icons.pause_circle_rounded
                        : Icons.downloading_rounded,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: accent.withAlpha(28),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: accent.withAlpha(90)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: displayAccent,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                isPaused ? 'PAUSED' : 'DOWNLOADING',
                                style: TextStyle(
                                  color: displayAccent,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.9,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppTheme.onSurface(context),
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 26),

              // Circular Neon Arc Gauge
              SizedBox(
                width: 154,
                height: 154,
                child: CustomPaint(
                  painter: NeonArcPainter(
                    progress: entity.progress,
                    neonColor: accent,
                    glowColor: accent.withAlpha(80),
                    trackColor: AppTheme.onSurface(context).withAlpha(18),
                    strokeWidth: 9.5,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$pct%',
                          style: TextStyle(
                            color: AppTheme.onSurface(context),
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${_formatBytes(entity.receivedBytes)} / ${_formatBytes(entity.totalBytes)}',
                          style: TextStyle(
                            color: AppTheme.dimText(context),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 26),

              // Action Controls
              Row(
                children: [
                  Expanded(
                    child: isPaused
                        ? CyberGradientButton(
                            label: 'Resume',
                            icon: Icons.play_arrow_rounded,
                            height: 46,
                            borderRadius: 13,
                            colors: const [
                              AppTheme.kWarningAmber,
                              AppTheme.neonCyan,
                            ],
                            onPressed: onPrimaryAction,
                          )
                        : OutlinedButton.icon(
                            onPressed: onPrimaryAction,
                            icon: Icon(
                              Icons.pause_rounded,
                              size: 19,
                              color: displayAccent,
                            ),
                            label: Text(
                              'Pause',
                              style: TextStyle(
                                color: displayAccent,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: accent.withAlpha(20),
                              side: BorderSide(color: accent.withAlpha(110)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(13),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 13),
                            ),
                          ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onCancel,
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: AppTheme.kErrorRed,
                      ),
                      label: const Text(
                        'Cancel',
                        style: TextStyle(
                          color: AppTheme.kErrorRed,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: AppTheme.kErrorRed.withAlpha(18),
                        side: BorderSide(
                          color: AppTheme.kErrorRed.withAlpha(105),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                      ),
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

class _MediaThumb extends StatelessWidget {
  final String? thumbnailUrl;
  final Color accentColor;
  final IconData fallbackIcon;

  const _MediaThumb({
    required this.thumbnailUrl,
    required this.accentColor,
    required this.fallbackIcon,
  });

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: 68,
      height: 68,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accentColor.withAlpha(55),
            accentColor.withAlpha(20),
          ],
        ),
        border: Border.all(color: accentColor.withAlpha(80)),
      ),
      child: Icon(fallbackIcon, color: accentColor, size: 28),
    );

    if (thumbnailUrl == null || thumbnailUrl!.isEmpty) return fallback;

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Image.network(
        thumbnailUrl!,
        width: 68,
        height: 68,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      ),
    );
  }
}
