import 'package:flutter/material.dart';

import '../../../../core/themes/app_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/downloaded_file_info.dart';
import 'meta_chip.dart';

/// Full-bleed 16:9 cinematic Media Vault card faithfully built from Stitch
/// `MediaLibraryVault.html`, including the Vermilion biometric VAULT lock state.
class FileListCard extends StatelessWidget {
  final DownloadedFileInfo file;
  final bool isLocked;
  final VoidCallback onOpen;
  final VoidCallback onShare;
  final VoidCallback onLock;
  final VoidCallback onDelete;

  const FileListCard({
    super.key,
    required this.file,
    required this.isLocked,
    required this.onOpen,
    required this.onShare,
    required this.onLock,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final primary = AppTheme.primary(context);
    final hasThumb = file.metadata?.thumbnailUrl != null;

    return GlassCard(
      borderRadius: 16,
      accentColor: isLocked ? primary : null,
      borderAlpha: isLocked ? 0.55 : 0.0,
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 16:9 Cinema Frame
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Container(
                  color: AppTheme.surface(context),
                  child: hasThumb
                      ? Opacity(
                          opacity: isLocked ? 0.30 : 1.0,
                          child: Image.network(
                            file.metadata!.thumbnailUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => _mediaPlaceholder(context),
                          ),
                        )
                      : _mediaPlaceholder(context),
                ),

                // Locked VAULT Overlay
                if (isLocked)
                  Container(
                    color: AppTheme.darkSurfaceLowest.withAlpha(165),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: primary,
                          ),
                          child: Icon(
                            Icons.lock_rounded,
                            color: AppTheme.onPrimary(context),
                            size: 20,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'FACE ID • VAULT',
                          style: AppTheme.monoStyle(
                            context,
                            size: 11,
                            weight: FontWeight.w600,
                            color: AppTheme.darkOnSurface,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ],
                    ),
                  ),

                // Top-right action menu
                Positioned(
                  top: 6,
                  right: 6,
                  child: PopupMenuButton<String>(
                    padding: EdgeInsets.zero,
                    icon: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppTheme.darkSurfaceLowest.withAlpha(200),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppTheme.darkOutlineVariant,
                        ),
                      ),
                      child: const Icon(
                        Icons.more_horiz_rounded,
                        color: AppTheme.darkOnSurface,
                        size: 18,
                      ),
                    ),
                    color: AppTheme.surfaceLow(context),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(color: AppTheme.hairline(context)),
                    ),
                    onSelected: (v) {
                      if (v == 'play') onOpen();
                      if (v == 'share') onShare();
                      if (v == 'lock') onLock();
                      if (v == 'delete') onDelete();
                    },
                    itemBuilder: (ctx) => _buildMenuItems(ctx),
                  ),
                ),

                // Bottom-right monospace duration badge
                if (file.displayDuration != null)
                  Positioned(
                    right: 8,
                    bottom: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.darkSurfaceLowest.withAlpha(225),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        file.displayDuration!,
                        style: AppTheme.monoStyle(
                          context,
                          size: 11,
                          weight: FontWeight.w600,
                          color: AppTheme.darkOnSurface,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Metadata Footer
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        file.displayTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.titleStyle(context, size: 15),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        isLocked
                            ? 'ENCRYPTED • ${file.formattedSize}'
                            : '${file.isVideo ? 'VIDEO' : file.isAudio ? 'AUDIO' : 'FILE'} • ${file.formattedSize}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.monoStyle(
                          context,
                          size: 11.5,
                          color: isLocked ? primary : AppTheme.dimText(context),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                MetaChip(
                  text: isLocked ? 'VAULT' : file.extension.toUpperCase(),
                  filledPrimary: isLocked,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _mediaPlaceholder(BuildContext context) {
    return Center(
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: AppTheme.surfaceHigh(context),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.hairline(context)),
        ),
        child: Icon(
          file.isAudio ? Icons.graphic_eq_rounded : Icons.play_arrow_rounded,
          color: AppTheme.primary(context),
          size: 24,
        ),
      ),
    );
  }

  List<PopupMenuEntry<String>> _buildMenuItems(BuildContext context) {
    return [
      PopupMenuItem(
        value: 'play',
        child: Row(
          children: [
            Icon(
              Icons.play_arrow_rounded,
              color: AppTheme.primary(context),
              size: 18,
            ),
            const SizedBox(width: 10),
            Text(
              file.isVideo ? 'Play Video' : 'Play Audio',
              style: AppTheme.bodyStyle(context, size: 13.5),
            ),
          ],
        ),
      ),
      PopupMenuItem(
        value: 'share',
        child: Row(
          children: [
            Icon(
              Icons.ios_share_rounded,
              color: AppTheme.onSurface(context),
              size: 17,
            ),
            const SizedBox(width: 10),
            Text('Share', style: AppTheme.bodyStyle(context, size: 13.5)),
          ],
        ),
      ),
      PopupMenuItem(
        value: 'lock',
        child: Row(
          children: [
            Icon(
              isLocked ? Icons.lock_open_rounded : Icons.lock_outline_rounded,
              color: AppTheme.primary(context),
              size: 17,
            ),
            const SizedBox(width: 10),
            Text(
              isLocked ? 'Unlock File' : 'Move to Vault',
              style: AppTheme.bodyStyle(context, size: 13.5),
            ),
          ],
        ),
      ),
      const PopupMenuDivider(),
      PopupMenuItem(
        value: 'delete',
        child: Row(
          children: [
            Icon(
              Icons.delete_outline_rounded,
              color: AppTheme.error(context),
              size: 17,
            ),
            const SizedBox(width: 10),
            Text(
              'Delete',
              style: AppTheme.bodyStyle(
                context,
                size: 13.5,
                color: AppTheme.error(context),
              ),
            ),
          ],
        ),
      ),
    ];
  }
}
