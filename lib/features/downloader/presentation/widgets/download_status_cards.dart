import 'package:flutter/material.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/download_entity.dart';

/// Tonal shimmer card shown while resolving media streams.
class DownloadFetchingCard extends StatelessWidget {
  const DownloadFetchingCard({super.key});

  @override
  Widget build(BuildContext context) {
    final primary = AppTheme.primary(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        GlassCard(
          borderRadius: 16,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AspectRatio(
                aspectRatio: 16 / 9,
                child: CyberShimmer(height: 180, borderRadius: 10),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(primary),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'RESOLVING STREAM METADATA...',
                    style: AppTheme.monoStyle(
                      context,
                      size: 11.5,
                      weight: FontWeight.w600,
                      color: primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const CyberShimmer(height: 16, width: 220, borderRadius: 6),
              const SizedBox(height: 8),
              const CyberShimmer(height: 11, width: 140, borderRadius: 5),
            ],
          ),
        ),
      ],
    );
  }
}

/// Completed download studio card matching Stitch `DownloadsStudio.html`.
class DownloadCompletedCard extends StatelessWidget {
  final DownloadEntity entity;
  final VoidCallback onDismiss;

  const DownloadCompletedCard({
    super.key,
    required this.entity,
    required this.onDismiss,
  });

  String _formatBytes(int bytes) {
    if (bytes <= 0) return 'SAVED';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final title =
        entity.title.isNotEmpty ? entity.title : 'Download Complete';
    final successColor = AppTheme.success(context);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        GlassCard(
          borderRadius: 16,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppTheme.surface(context),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppTheme.hairline(context)),
                    ),
                    child: Icon(
                      Icons.check_circle_rounded,
                      color: successColor,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.titleStyle(context, size: 15),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${_formatBytes(entity.totalBytes)} • SAVED TO VAULT',
                          style: AppTheme.monoStyle(
                            context,
                            size: 11,
                            color: successColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: OutlinedButton(
                  onPressed: onDismiss,
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppTheme.surface(context),
                    foregroundColor: AppTheme.onSurface(context),
                    side: BorderSide(color: AppTheme.hairline(context)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Done',
                    style: AppTheme.titleStyle(context, size: 14),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Architectural failure telemetry card with clear diagnostic message.
class DownloadFailedCard extends StatelessWidget {
  final Failure failure;
  final VoidCallback onDismiss;

  const DownloadFailedCard({
    super.key,
    required this.failure,
    required this.onDismiss,
  });

  (IconData, String) _metaForFailure() {
    if (failure is NetworkFailure) {
      return (Icons.wifi_off_rounded, 'NO CONNECTION');
    } else if (failure is StorageFailure) {
      return (Icons.sd_storage_rounded, 'STORAGE FULL');
    } else if (failure is PermissionFailure) {
      return (Icons.lock_outline_rounded, 'PERMISSION DENIED');
    } else if (failure is ValidationFailure) {
      return (Icons.error_outline_rounded, 'INVALID URL');
    } else if (failure is FormatFailure) {
      return (Icons.broken_image_outlined, 'UNSUPPORTED FORMAT');
    } else if (failure is TimeoutFailure) {
      return (Icons.timer_off_outlined, 'TIMEOUT');
    }
    return (Icons.cloud_off_rounded, 'CAPTURE FAILED');
  }

  @override
  Widget build(BuildContext context) {
    final (icon, code) = _metaForFailure();
    final errColor = AppTheme.error(context);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        GlassCard(
          borderRadius: 16,
          accentColor: errColor,
          borderAlpha: 0.6,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: errColor.withAlpha(24),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: errColor.withAlpha(90)),
                    ),
                    child: Icon(icon, color: errColor, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          code,
                          style: AppTheme.monoStyle(
                            context,
                            size: 11,
                            weight: FontWeight.w700,
                            color: errColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          failure.message,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.bodyStyle(
                            context,
                            size: 13.5,
                            color: AppTheme.dimText(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: OutlinedButton(
                  onPressed: onDismiss,
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppTheme.surface(context),
                    foregroundColor: AppTheme.onSurface(context),
                    side: BorderSide(color: AppTheme.hairline(context)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Dismiss',
                    style: AppTheme.titleStyle(context, size: 14),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
