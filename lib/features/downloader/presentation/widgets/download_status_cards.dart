import 'package:flutter/material.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/download_entity.dart';

/// Cyber Glass shimmer card shown while resolving media metadata.
class DownloadFetchingCard extends StatelessWidget {
  const DownloadFetchingCard({super.key});

  @override
  Widget build(BuildContext context) {
    final cyan = AppTheme.accentCyan(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
      children: [
        GlassCard(
          accentColor: AppTheme.neonCyan,
          borderAlpha: 0.30,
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
                      borderRadius: BorderRadius.circular(14),
                      gradient: AppTheme.brandGradient,
                      boxShadow: AppTheme.neonGlow(
                        AppTheme.neonCyan,
                        intensity: 0.6,
                      ),
                    ),
                    child: const Center(
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppTheme.kOnGradient,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Resolving Media...',
                          style: TextStyle(
                            color: AppTheme.onSurface(context),
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Inspecting streams & best qualities',
                          style: TextStyle(
                            color: AppTheme.dimText(context),
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const CyberShimmer(height: 14, width: 220, borderRadius: 7),
              const SizedBox(height: 10),
              const CyberShimmer(height: 10, width: 140, borderRadius: 6),
              const SizedBox(height: 18),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  minHeight: 6,
                  backgroundColor: AppTheme.onSurface(context).withAlpha(18),
                  valueColor: AlwaysStoppedAnimation<Color>(cyan),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Cyber Glass success card shown when a download completes.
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

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
      children: [
        GlassCard(
          accentColor: AppTheme.kSuccessGreen,
          borderAlpha: 0.36,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _CompletedThumb(thumbnailUrl: entity.thumbnailUrl),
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
                            color: AppTheme.kSuccessGreen.withAlpha(28),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppTheme.kSuccessGreen.withAlpha(100),
                            ),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.check_circle_rounded,
                                color: AppTheme.kSuccessGreen,
                                size: 12,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'SAVED TO LIBRARY',
                                style: TextStyle(
                                  color: AppTheme.kSuccessGreen,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.8,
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
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _formatBytes(entity.totalBytes),
                          style: TextStyle(
                            color: AppTheme.dimText(context),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: onDismiss,
                  icon: const Icon(
                    Icons.check_rounded,
                    size: 18,
                    color: AppTheme.kSuccessGreen,
                  ),
                  label: Text(
                    'Done',
                    style: TextStyle(
                      color: AppTheme.onSurface(context),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppTheme.kSuccessGreen.withAlpha(20),
                    side: BorderSide(
                      color: AppTheme.kSuccessGreen.withAlpha(90),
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
        ),
      ],
    );
  }
}

class _CompletedThumb extends StatelessWidget {
  final String? thumbnailUrl;

  const _CompletedThumb({required this.thumbnailUrl});

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: 68,
      height: 68,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: AppTheme.kSuccessGreen.withAlpha(28),
        border: Border.all(color: AppTheme.kSuccessGreen.withAlpha(90)),
      ),
      child: const Icon(
        Icons.check_circle_rounded,
        color: AppTheme.kSuccessGreen,
        size: 30,
      ),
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

/// Cyber Glass failure card with contextual icon and clear message.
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
      return (Icons.sd_storage_rounded, 'Insufficient Storage');
    } else if (failure is PermissionFailure) {
      return (Icons.lock_outline_rounded, 'Permission Denied');
    } else if (failure is ValidationFailure) {
      return (Icons.error_outline_rounded, 'Invalid Link');
    } else if (failure is FormatFailure) {
      return (Icons.broken_image_outlined, 'Unsupported Format');
    } else if (failure is TimeoutFailure) {
      return (Icons.timer_off_outlined, 'Request Timed Out');
    }
    return (Icons.cloud_off_rounded, 'Download Failed');
  }

  @override
  Widget build(BuildContext context) {
    final (icon, title) = _metaForFailure();

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
      children: [
        GlassCard(
          accentColor: AppTheme.kErrorRed,
          borderAlpha: 0.36,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppTheme.kErrorRed.withAlpha(26),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppTheme.kErrorRed.withAlpha(90),
                      ),
                    ),
                    child: Icon(icon, color: AppTheme.kErrorRed, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            color: AppTheme.onSurface(context),
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          failure.message,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppTheme.dimText(context),
                            fontSize: 13,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: onDismiss,
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: AppTheme.kErrorRed,
                  ),
                  label: const Text(
                    'Dismiss',
                    style: TextStyle(
                      color: AppTheme.kErrorRed,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppTheme.kErrorRed.withAlpha(18),
                    side: BorderSide(
                      color: AppTheme.kErrorRed.withAlpha(95),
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
        ),
      ],
    );
  }
}
