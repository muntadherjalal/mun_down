import 'package:flutter/material.dart';

import '../../../../core/themes/app_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/download_entity.dart';

/// Hero Media Telemetry Card faithfully built from Stitch `DownloadsStudio.html`:
/// - Full-bleed 16:9 thumbnail preview with top-left monospace status tag
/// - Crisp hairline-separated kinetic telemetry section (`68%` in RedHatMono
///   Vermilion + `32.4 MB / 48.0 MB` + precision recessed pill bar)
/// - Tactile primary Vermilion Pause/Resume button + bordered Cancel button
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

  String _hostFromUrl(String url) {
    try {
      final host = Uri.parse(url).host.replaceFirst('www.', '');
      return host.isNotEmpty ? host : 'direct stream';
    } catch (_) {
      return 'direct stream';
    }
  }

  @override
  Widget build(BuildContext context) {
    final pct = (entity.progress * 100).clamp(0, 100).round();
    final primary = AppTheme.primary(context);
    final statusAccent = isPaused ? AppTheme.warning(context) : primary;
    final title = entity.title.isNotEmpty
        ? entity.title
        : (isPaused ? 'Paused Stream' : 'Capturing Stream…');

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        GlassCard(
          borderRadius: 16,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 16:9 Thumbnail Frame + Status Pill
              AspectRatio(
                aspectRatio: 16 / 9,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _HeroThumbnail(
                        thumbnailUrl: entity.thumbnailUrl,
                        fallbackIcon: isPaused
                            ? Icons.pause_rounded
                            : Icons.downloading_rounded,
                      ),
                      Positioned(
                        top: 10,
                        left: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isPaused
                                ? AppTheme.surfaceLowest(context).withAlpha(230)
                                : AppTheme.primaryContainer(context),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: statusAccent.withAlpha(90),
                            ),
                          ),
                          child: Text(
                            isPaused ? 'PAUSED • STREAM' : 'DOWNLOADING • HD',
                            style: AppTheme.monoStyle(
                              context,
                              size: 10.5,
                              weight: FontWeight.w600,
                              color: isPaused
                                  ? AppTheme.warning(context)
                                  : AppTheme.onPrimaryContainer(context),
                              letterSpacing: 0.7,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Media Title & Host Telemetry
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.titleStyle(
                  context,
                  size: 16,
                  weight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${_hostFromUrl(entity.originalUrl)} • LOCAL VAULT',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.monoStyle(context, size: 11.5),
              ),
              const SizedBox(height: 16),

              // Hairline Divider + Kinetic Progress Telemetry
              Container(
                padding: const EdgeInsets.only(top: 14),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: AppTheme.hairline(context)),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '$pct%',
                          style: AppTheme.monoStyle(
                            context,
                            size: 28,
                            weight: FontWeight.w700,
                            color: statusAccent,
                            letterSpacing: -0.5,
                          ),
                        ),
                        Flexible(
                          child: Text(
                            '${_formatBytes(entity.receivedBytes)} / ${_formatBytes(entity.totalBytes)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.monoStyle(
                              context,
                              size: 13,
                              weight: FontWeight.w500,
                              color: AppTheme.onSurface(context),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Precision Recessed Progress Bar
                    Container(
                      height: 10,
                      width: double.infinity,
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceHighest(context),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: LayoutBuilder(
                        builder: (context, constraints) => Align(
                          alignment: Alignment.centerLeft,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            curve: const Cubic(0.25, 1, 0.5, 1),
                            width: constraints.maxWidth *
                                entity.progress.clamp(0.02, 1.0),
                            decoration: BoxDecoration(
                              color: statusAccent,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isPaused ? 'SUSPENDED' : 'ACTIVE STREAM',
                          style: AppTheme.monoStyle(context, size: 11),
                        ),
                        Text(
                          '${100 - pct}% REMAINING',
                          style: AppTheme.monoStyle(context, size: 11),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Tactile Primary Pause/Resume + Secondary Cancel
              Row(
                children: [
                  Expanded(
                    child: CyberGradientButton(
                      label: isPaused ? 'Resume' : 'Pause',
                      icon: isPaused
                          ? Icons.play_arrow_rounded
                          : Icons.pause_rounded,
                      height: 46,
                      borderRadius: 12,
                      onPressed: onPrimaryAction,
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    height: 46,
                    child: OutlinedButton(
                      onPressed: onCancel,
                      style: OutlinedButton.styleFrom(
                        backgroundColor: AppTheme.surface(context),
                        foregroundColor: AppTheme.onSurface(context),
                        side: BorderSide(color: AppTheme.hairline(context)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                      ),
                      child: Text(
                        'Cancel',
                        style: AppTheme.titleStyle(context, size: 14),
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

class _HeroThumbnail extends StatelessWidget {
  final String? thumbnailUrl;
  final IconData fallbackIcon;

  const _HeroThumbnail({
    required this.thumbnailUrl,
    required this.fallbackIcon,
  });

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      color: AppTheme.surface(context),
      child: Center(
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: AppTheme.surfaceHigh(context),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.hairline(context)),
          ),
          child: Icon(
            fallbackIcon,
            color: AppTheme.primary(context),
            size: 28,
          ),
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
