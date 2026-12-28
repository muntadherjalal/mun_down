import 'package:flutter/material.dart';

import '../../../../core/themes/app_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/downloaded_file_info.dart';

/// Lush Apple Music-style Liquid Glass list row for Library List mode.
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
    final hasThumb = file.metadata?.thumbnailUrl != null && !isLocked;

    return GlassCard(
      borderRadius: 20,
      accentColor: isLocked ? primary : null,
      borderAlpha: isLocked ? 0.36 : 0.0,
      onTap: onOpen,
      padding: const EdgeInsets.fromLTRB(12, 12, 6, 12),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              width: 62,
              height: 62,
              child: hasThumb
                  ? Image.network(
                      file.metadata!.thumbnailUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => _thumbPlaceholder(context),
                    )
                  : _thumbPlaceholder(context),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  file.displayTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.titleStyle(context, size: 15.5),
                ),
                const SizedBox(height: 4),
                Text(
                  isLocked
                      ? 'Private Vault • ${file.formattedSize}'
                      : '${file.extension.toUpperCase()} • ${file.formattedSize}'
                          '${file.displayDuration != null ? ' • ${file.displayDuration}' : ''}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.monoStyle(
                    context,
                    size: 12.5,
                    color: isLocked ? primary : AppTheme.dimText(context),
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: Icon(
              Icons.more_horiz_rounded,
              color: AppTheme.dimText(context),
              size: 20,
            ),
            color: AppTheme.surfaceLow(context),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(color: AppTheme.hairline(context)),
            ),
            onSelected: (v) {
              if (v == 'play') onOpen();
              if (v == 'share') onShare();
              if (v == 'lock') onLock();
              if (v == 'delete') onDelete();
            },
            itemBuilder: (ctx) => [
              PopupMenuItem(
                value: 'play',
                child: Text(
                  file.isVideo ? 'Play Video' : 'Play Audio',
                  style: AppTheme.bodyStyle(ctx, size: 14),
                ),
              ),
              PopupMenuItem(
                value: 'share',
                child: Text('Share', style: AppTheme.bodyStyle(ctx, size: 14)),
              ),
              PopupMenuItem(
                value: 'lock',
                child: Text(
                  isLocked ? 'Unlock' : 'Move to Vault',
                  style: AppTheme.bodyStyle(ctx, size: 14),
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Text(
                  'Delete',
                  style: AppTheme.bodyStyle(
                    ctx,
                    size: 14,
                    color: AppTheme.error(ctx),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _thumbPlaceholder(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isLocked
              ? [AppTheme.roseCrimson.withAlpha(80), const Color(0xFF281224)]
              : [const Color(0xFF3E182A), const Color(0xFF1A1221)],
        ),
      ),
      child: Icon(
        isLocked
            ? Icons.lock_rounded
            : file.isAudio
                ? Icons.music_note_rounded
                : Icons.play_arrow_rounded,
        color: Colors.white,
        size: 26,
      ),
    );
  }
}
