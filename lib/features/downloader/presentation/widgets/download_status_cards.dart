import 'package:flutter/material.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/download_entity.dart';

/// Liquid Glass shimmer card shown while preparing media streams.
class DownloadFetchingCard extends StatelessWidget {
  const DownloadFetchingCard({super.key});

  @override
  Widget build(BuildContext context) {
    final primary = AppTheme.primary(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 118),
      children: [
        GlassCard(
          borderRadius: 28,
          accentColor: AppTheme.roseCrimson,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AspectRatio(
                aspectRatio: 16 / 9,
                child: CyberShimmer(height: 180, borderRadius: 18),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  SizedBox(
                    width: 17,
                    height: 17,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      valueColor: AlwaysStoppedAnimation<Color>(primary),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Preparing media...',
                    style: AppTheme.titleStyle(
                      context,
                      size: 15,
                      color: primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const CyberShimmer(height: 16, width: 220, borderRadius: 8),
              const SizedBox(height: 8),
              const CyberShimmer(height: 12, width: 140, borderRadius: 6),
            ],
          ),
        ),
      ],
    );
  }
}

/// Liquid Glass completion card matching Apple Music aesthetics.
class DownloadCompletedCard extends StatelessWidget {
  final DownloadEntity entity;
  final VoidCallback onDismiss;

  const DownloadCompletedCard({
    super.key,
    required this.entity,
    required this.onDismiss,
  });

  String _formatBytes(int bytes) {
    if (bytes <= 0) return 'Saved';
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
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 118),
      children: [
        GlassCard(
          borderRadius: 28,
          accentColor: successColor,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: successColor.withAlpha(32),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: successColor.withAlpha(90)),
                    ),
                    child: Icon(
                      Icons.check_circle_rounded,
                      color: successColor,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.titleStyle(context, size: 16),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Saved to Library • ${_formatBytes(entity.totalBytes)}',
                          style: AppTheme.monoStyle(
                            context,
                            size: 12.5,
                            color: successColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              CyberGradientButton(
                label: 'Done',
                icon: Icons.check_rounded,
                height: 46,
                borderRadius: 999,
                colors: [successColor, const Color(0xFF28B84C)],
                onPressed: onDismiss,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Liquid Glass failure card with clear human-friendly status message.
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
      return (Icons.wifi_off_rounded, 'No Internet Connection');
    } else if (failure is StorageFailure) {
      return (Icons.sd_storage_rounded, 'Storage Full');
    } else if (failure is PermissionFailure) {
      return (Icons.lock_outline_rounded, 'Permission Denied');
    } else if (failure is ValidationFailure) {
      return (Icons.error_outline_rounded, 'Invalid Link');
    } else if (failure is FormatFailure) {
      return (Icons.broken_image_outlined, 'Unsupported Format');
    } else if (failure is TimeoutFailure) {
      return (Icons.timer_off_outlined, 'Connection Timed Out');
    }
    return (Icons.cloud_off_rounded, 'Download Failed');
  }

  @override
  Widget build(BuildContext context) {
    final (icon, title) = _metaForFailure();
    final errColor = AppTheme.error(context);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 118),
      children: [
        GlassCard(
          borderRadius: 28,
          accentColor: errColor,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: errColor.withAlpha(28),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: errColor.withAlpha(90)),
                    ),
                    child: Icon(icon, color: errColor, size: 24),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: AppTheme.titleStyle(context, size: 16),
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
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: OutlinedButton(
                  onPressed: onDismiss,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.onSurface(context),
                    side: BorderSide(color: AppTheme.hairline(context)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  child: Text(
                    'Dismiss',
                    style: AppTheme.titleStyle(context, size: 14.5),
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
