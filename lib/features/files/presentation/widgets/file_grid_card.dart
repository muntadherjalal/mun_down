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
            ? Icons.videocam_rounded
            : file.isAudio
                ? Icons.audiotrack_rounded
                : Icons.insert_drive_file_rounded;

    final hasThumb = file.metadata?.thumbnailUrl != null && !isLocked;

    return GlassCard(
      borderRadius: 18,
      accentColor: isLocked ? AppTheme.kWarningAmber : accentColor,
      borderAlpha: isLocked ? 0.36 : 0.2,
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Poster / Thumbnail area
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        accentColor.withAlpha(46),
                        accentColor.withAlpha(14),
                      ],
                    ),
                  ),
                  child: hasThumb
                      ? Image.network(
                          file.metadata!.thumbnailUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              Icon(iconData, color: accentColor, size: 38),
                        )
                      : Icon(iconData, color: accentColor, size: 38),
                ),

                // Subtle bottom scrim for legibility
                if (hasThumb)
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            AppTheme.kPlayerBg.withAlpha(130),
                          ],
                          stops: const [0.45, 1.0],
                        ),
                      ),
                    ),
                  ),

                // Center Play emblem on thumbnail
                if (hasThumb)
                  Center(
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.kPlayerBg.withAlpha(150),
                        border: Border.all(
                          color: AppTheme.kOnGradient.withAlpha(160),
                        ),
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        color: AppTheme.kOnGradient,
                        size: 22,
                      ),
                    ),
                  ),

                // Top-left format / lock badge
                Positioned(
                  left: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2.5,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.kPlayerBg.withAlpha(175),
                      borderRadius: BorderRadius.circular(7),
                      border: Border.all(
                        color: accentColor.withAlpha(110),
                        width: 0.8,
                      ),
                    ),
                    child: Text(
                      isLocked ? 'VAULT' : file.extension.toUpperCase(),
                      style: TextStyle(
                        color: isLocked
                            ? AppTheme.kWarningAmber
                            : AppTheme.kOnGradient,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                ),

                // Top-right quick menu
                Positioned(
                  right: 2,
                  top: 2,
                  child: PopupMenuButton<String>(
                    padding: EdgeInsets.zero,
                    icon: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.kPlayerBg.withAlpha(140),
                      ),
                      child: const Icon(
                        Icons.more_vert_rounded,
                        color: AppTheme.kOnGradient,
                        size: 16,
                      ),
                    ),
                    color: AppTheme.surface(context),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(color: AppTheme.glassBorder(context)),
                    ),
                    onSelected: (value) {
                      if (value == 'share') onShare();
                      if (value == 'lock') onLock();
                      if (value == 'delete') onDelete();
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'share',
                        child: Row(
                          children: [
                            Icon(
                              Icons.share_rounded,
                              color: AppTheme.accentPurple(context),
                              size: 17,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Share',
                              style: TextStyle(
                                color: AppTheme.onSurface(context),
                              ),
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
                              size: 17,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              isLocked ? 'Unlock' : 'Lock',
                              style: TextStyle(
                                color: AppTheme.onSurface(context),
                              ),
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
                              size: 17,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Delete',
                              style: TextStyle(color: AppTheme.kErrorRed),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Bottom-right duration badge
                if (file.displayDuration != null && !isLocked)
                  Positioned(
                    right: 8,
                    bottom: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.kPlayerBg.withAlpha(190),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        file.displayDuration!,
                        style: const TextStyle(
                          color: AppTheme.kOnGradient,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Metadata area
          Padding(
            padding: const EdgeInsets.all(11),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  file.displayTitle,
                  style: TextStyle(
                    color: AppTheme.onSurface(context),
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    MetaChip(text: file.formattedSize, color: accentColor),
                    const Spacer(),
                    Icon(
                      iconData,
                      color: isLocked
                          ? AppTheme.kWarningAmber
                          : AppTheme.dimText(context),
                      size: 15,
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
}
