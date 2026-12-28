import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../../core/themes/app_theme.dart';
import '../../domain/entities/downloaded_file_info.dart';

/// Apple Music full-bleed rounded square artwork card with frosted duration pill
/// and authentic frosted-glass Face ID "Vault" overlay when locked — matching
/// our approved Apple Music × iOS 26 showcase.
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
    final hasThumb = file.metadata?.thumbnailUrl != null;
    final radius = BorderRadius.circular(22);

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: AppTheme.cardShadow(context),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Material(
          color: AppTheme.surface(context),
          child: InkWell(
            onTap: onOpen,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Full-bleed artwork or rich gradient placeholder
                if (hasThumb)
                  Image.network(
                    file.metadata!.thumbnailUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => _artPlaceholder(context),
                  )
                else
                  _artPlaceholder(context),

                // Subtle bottom scrim for legibility
                if (!isLocked)
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withAlpha(20),
                            Colors.transparent,
                            Colors.black.withAlpha(185),
                          ],
                          stops: const [0.0, 0.45, 1.0],
                        ),
                      ),
                    ),
                  ),

                // Authentic Frosted Liquid Glass "Vault" overlay when locked
                if (isLocked)
                  BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.white.withAlpha(65),
                            Colors.black.withAlpha(120),
                          ],
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.face_retouching_natural_rounded,
                            color: Colors.white.withAlpha(240),
                            size: 38,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Vault',
                            style: AppTheme.titleStyle(
                              context,
                              size: 16,
                              weight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Specular glass border overlay
                IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: radius,
                      border: Border.all(
                        color: Colors.white.withAlpha(isLocked ? 80 : 38),
                        width: 1,
                      ),
                    ),
                  ),
                ),

                // Top-right frosted menu button
                Positioned(
                  top: 6,
                  right: 6,
                  child: PopupMenuButton<String>(
                    padding: EdgeInsets.zero,
                    icon: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.black.withAlpha(115),
                        border: Border.all(
                          color: Colors.white.withAlpha(55),
                          width: 0.8,
                        ),
                      ),
                      child: const Icon(
                        Icons.more_horiz_rounded,
                        color: Colors.white,
                        size: 17,
                      ),
                    ),
                    color: AppTheme.surfaceLow(context),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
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
                          style: AppTheme.bodyStyle(ctx, size: 14),
                        ),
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
                ),

                // Bottom title + frosted duration pill
                if (!isLocked)
                  Positioned(
                    left: 11,
                    right: 11,
                    bottom: 10,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Text(
                            file.displayTitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.titleStyle(
                              context,
                              size: 13,
                              weight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        if (file.displayDuration != null) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withAlpha(140),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: Colors.white.withAlpha(40),
                                width: 0.7,
                              ),
                            ),
                            child: Text(
                              file.displayDuration!,
                              style: AppTheme.monoStyle(
                                context,
                                size: 10.5,
                                weight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _artPlaceholder(BuildContext context) {
    final gradientColors = file.isAudio
        ? const [Color(0xFF4A1942), Color(0xFF1A0F24)]
        : const [Color(0xFF3E1420), Color(0xFF16101B)];

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ),
      ),
      child: Center(
        child: Icon(
          file.isAudio ? Icons.music_note_rounded : Icons.play_circle_filled_rounded,
          color: AppTheme.roseCrimson.withAlpha(220),
          size: 44,
        ),
      ),
    );
  }
}
