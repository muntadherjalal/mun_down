import 'package:flutter/material.dart';

import '../../../../core/themes/app_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/downloaded_file_info.dart';
import 'meta_chip.dart';

class FileGridCard extends StatelessWidget {
  final DownloadedFileInfo file;
  final bool isLocked;
  final VoidCallback onOpen;
  final VoidCallback onShare;
  final VoidCallback onLock;
  final VoidCallback onDelete;

  const FileGridCard({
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
          Expanded(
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
                            errorBuilder: (_, _, _) => _placeholder(context),
                          ),
                        )
                      : _placeholder(context),
                ),
                if (isLocked)
                  Container(
                    color: AppTheme.darkSurfaceLowest.withAlpha(165),
                    child: Center(
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: primary,
                        ),
                        child: Icon(
                          Icons.lock_rounded,
                          color: AppTheme.onPrimary(context),
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  right: 4,
                  top: 4,
                  child: PopupMenuButton<String>(
                    padding: EdgeInsets.zero,
                    icon: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: AppTheme.darkSurfaceLowest.withAlpha(195),
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: const Icon(
                        Icons.more_horiz_rounded,
                        color: AppTheme.darkOnSurface,
                        size: 16,
                      ),
                    ),
                    color: AppTheme.surfaceLow(context),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: AppTheme.hairline(context)),
                    ),
                    onSelected: (v) {
                      if (v == 'share') onShare();
                      if (v == 'lock') onLock();
                      if (v == 'delete') onDelete();
                    },
                    itemBuilder: (ctx) => [
                      PopupMenuItem(
                        value: 'share',
                        child: Text(
                          'Share',
                          style: AppTheme.bodyStyle(ctx, size: 13),
                        ),
                      ),
                      PopupMenuItem(
                        value: 'lock',
                        child: Text(
                          isLocked ? 'Unlock' : 'Move to Vault',
                          style: AppTheme.bodyStyle(ctx, size: 13),
                        ),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text(
                          'Delete',
                          style: AppTheme.bodyStyle(
                            ctx,
                            size: 13,
                            color: AppTheme.error(ctx),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (file.displayDuration != null)
                  Positioned(
                    right: 6,
                    bottom: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.darkSurfaceLowest.withAlpha(220),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        file.displayDuration!,
                        style: AppTheme.monoStyle(
                          context,
                          size: 10,
                          color: AppTheme.darkOnSurface,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  file.displayTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.titleStyle(context, size: 13),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        file.formattedSize,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.monoStyle(context, size: 10.5),
                      ),
                    ),
                    const SizedBox(width: 6),
                    MetaChip(
                      text: isLocked ? 'VAULT' : file.extension.toUpperCase(),
                      filledPrimary: isLocked,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _placeholder(BuildContext context) {
    return Center(
      child: Icon(
        file.isAudio ? Icons.graphic_eq_rounded : Icons.play_arrow_rounded,
        color: AppTheme.primary(context),
        size: 30,
      ),
    );
  }
}
