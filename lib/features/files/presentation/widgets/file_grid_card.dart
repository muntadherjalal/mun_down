import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../../core/themes/app_theme.dart';
import '../../domain/entities/downloaded_file_info.dart';

/// Apple Music full-bleed continuous-squircle artwork card with Hero transition,
/// frosted duration pill, and frosted Liquid Glass Face ID "Vault" overlay.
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
    final squircle = ContinuousRectangleBorder(
      borderRadius: BorderRadius.circular(36),
    );

    return Hero(
      tag: 'media_art_${file.path}',
      child: Container(
        decoration: ShapeDecoration(
          shape: squircle,
          shadows: AppTheme.cardShadow(context),
        ),
        child: ClipPath(
          clipper: ShapeBorderClipper(shape: squircle),
          child: Material(
            color: AppTheme.surface(context),
            child: InkWell(
              onTap: onOpen,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (hasThumb)
                    Image.network(
                      file.metadata!.thumbnailUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => _artPlaceholder(context),
                    )
                  else
                    _artPlaceholder(context),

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
                              Colors.black.withAlpha(190),
                            ],
                            stops: const [0.0, 0.45, 1.0],
                          ),
                        ),
                      ),
                    ),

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
                              Colors.black.withAlpha(125),
                            ],
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              CupertinoIcons.lock_shield_fill,
                              color: Colors.white.withAlpha(240),
                              size: 36,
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

                  IgnorePointer(
                    child: Container(
                      decoration: ShapeDecoration(
                        shape: ContinuousRectangleBorder(
                          borderRadius: BorderRadius.circular(36),
                          side: BorderSide(
                            color: Colors.white.withAlpha(isLocked ? 85 : 38),
                            width: 1,
                          ),
                        ),
                      ),
                    ),
                  ),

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
                          CupertinoIcons.ellipsis,
                          color: Colors.white,
                          size: 16,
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
                          child: Row(
                            children: [
                              Icon(
                                CupertinoIcons.share,
                                size: 17,
                                color: AppTheme.onSurface(ctx),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'Share',
                                style: AppTheme.bodyStyle(ctx, size: 14),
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
                                    ? CupertinoIcons.lock_open
                                    : CupertinoIcons.lock,
                                size: 17,
                                color: AppTheme.primary(ctx),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                isLocked ? 'Unlock' : 'Move to Vault',
                                style: AppTheme.bodyStyle(ctx, size: 14),
                              ),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(
                                CupertinoIcons.trash,
                                size: 17,
                                color: AppTheme.error(ctx),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'Delete',
                                style: AppTheme.bodyStyle(
                                  ctx,
                                  size: 14,
                                  color: AppTheme.error(ctx),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  if (!isLocked)
                    Positioned(
                      left: 12,
                      right: 12,
                      bottom: 11,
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
                                color: Colors.black.withAlpha(145),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: Colors.white.withAlpha(42),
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
          file.isAudio
              ? CupertinoIcons.music_note_2
              : CupertinoIcons.play_circle_fill,
          color: AppTheme.roseCrimson.withAlpha(225),
          size: 42,
        ),
      ),
    );
  }
}
