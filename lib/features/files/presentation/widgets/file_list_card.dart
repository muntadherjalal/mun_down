import 'package:flutter/material.dart';

import '../../../../core/themes/app_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/downloaded_file_info.dart';
import 'meta_chip.dart';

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
    final accentColor = isLocked
        ? AppTheme.kWarningAmber
        : file.isVideo
            ? AppTheme.accentPurple(context)
            : file.isAudio
                ? AppTheme.accentCyan(context)
                : AppTheme.kWarningAmber;

    final iconData = isLocked
        ? Icons.lock_rounded
        : file.isVideo
            ? Icons.play_arrow_rounded
            : file.isAudio
                ? Icons.audiotrack_rounded
                : Icons.insert_drive_file_rounded;

    return GlassCard(
      borderRadius: 18,
      accentColor: isLocked ? AppTheme.kWarningAmber : accentColor,
      borderAlpha: isLocked ? 0.34 : 0.16,
      onTap: onOpen,
      padding: const EdgeInsets.fromLTRB(12, 12, 6, 12),
      child: Row(
        children: [
          // Cinematic thumbnail with duration/play overlay
          SizedBox(
            width: 72,
            height: 58,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(13),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        accentColor.withAlpha(55),
                        accentColor.withAlpha(20),
                      ],
                    ),
                    border: Border.all(color: accentColor.withAlpha(70)),
                  ),
                  child: file.metadata?.thumbnailUrl != null && !isLocked
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            file.metadata!.thumbnailUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) =>
                                Icon(iconData, color: accentColor, size: 26),
                          ),
                        )
                      : Icon(iconData, color: accentColor, size: 26),
                ),
                if (file.metadata?.thumbnailUrl != null && !isLocked)
                  Center(
                    child: Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.kPlayerBg.withAlpha(155),
                        border: Border.all(
                          color: AppTheme.kOnGradient.withAlpha(140),
                          width: 1,
                        ),
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        color: AppTheme.kOnGradient,
                        size: 16,
                      ),
                    ),
                  ),
                if (file.displayDuration != null && !isLocked)
                  Positioned(
                    right: 4,
                    bottom: 4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1.5,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.kPlayerBg.withAlpha(195),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        file.displayDuration!,
                        style: const TextStyle(
                          color: AppTheme.kOnGradient,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 13),

          // File details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  file.displayTitle,
                  style: TextStyle(
                    color: AppTheme.onSurface(context),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.1,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (file.displayAuthor != 'Unknown Author')
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      file.displayAuthor,
                      style: TextStyle(
                        color: AppTheme.dimText(context),
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    MetaChip(text: file.formattedSize, color: accentColor),
                    MetaChip(
                      text: file.extension.toUpperCase(),
                      color: accentColor,
                      outlined: true,
                    ),
                    if (isLocked)
                      const MetaChip(
                        text: 'VAULT',
                        icon: Icons.lock_rounded,
                        color: AppTheme.kWarningAmber,
                        outlined: true,
                      ),
                  ],
                ),
              ],
            ),
          ),

          // Action menu
          PopupMenuButton<String>(
            icon: Icon(
              Icons.more_vert_rounded,
              color: AppTheme.dimText(context),
              size: 20,
            ),
            color: AppTheme.surface(context),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: AppTheme.glassBorder(context)),
            ),
            onSelected: (value) {
              if (value == 'play') onOpen();
              if (value == 'share') onShare();
              if (value == 'lock') onLock();
              if (value == 'delete') onDelete();
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'play',
                child: Row(
                  children: [
                    Icon(
                      Icons.play_arrow_rounded,
                      color: AppTheme.accentCyan(context),
                      size: 18,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      file.isVideo ? 'Play Video' : 'Play Audio',
                      style: TextStyle(color: AppTheme.onSurface(context)),
                    ),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'share',
                child: Row(
                  children: [
                    Icon(
                      Icons.share_rounded,
                      color: AppTheme.accentPurple(context),
                      size: 18,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Share',
                      style: TextStyle(color: AppTheme.onSurface(context)),
                    ),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'lock',
                child: Row(
                  children: [
                    Icon(
                      isLocked
                          ? Icons.lock_open_rounded
                          : Icons.lock_rounded,
                      color: AppTheme.kWarningAmber,
                      size: 18,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      isLocked ? 'Unlock File' : 'Move to Vault',
                      style: TextStyle(color: AppTheme.onSurface(context)),
                    ),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(
                      Icons.delete_outline_rounded,
                      color: AppTheme.kErrorRed,
                      size: 18,
                    ),
                    SizedBox(width: 10),
                    Text(
                      'Delete',
                      style: TextStyle(color: AppTheme.kErrorRed),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
