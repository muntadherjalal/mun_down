import 'dart:io';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../../../../core/themes/app_theme.dart';
import '../../../../core/widgets/mundown_logo_mark.dart';
import '../../domain/entities/downloaded_file_info.dart';

/// Matte Obsidian Studio playback screen using media_kit (libmpv).
class VideoPlayerView extends StatefulWidget {
  final DownloadedFileInfo file;

  const VideoPlayerView({super.key, required this.file});

  @override
  State<VideoPlayerView> createState() => _VideoPlayerViewState();
}

class _VideoPlayerViewState extends State<VideoPlayerView> {
  Player? _player;
  VideoController? _controller;

  bool _hasError = false;
  String _errorMessage = 'Unable to play this file';
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _checkAndInitPlayer();
  }

  Future<void> _checkAndInitPlayer() async {
    final file = File(widget.file.path);
    if (!file.existsSync()) {
      if (mounted) {
        setState(() {
          _hasError = true;
          _errorMessage = 'File not found or deleted';
        });
      }
      return;
    }

    final length = await file.length();
    if (length == 0) {
      if (mounted) {
        setState(() {
          _hasError = true;
          _errorMessage = 'File is empty';
        });
      }
      return;
    }

    await _initPlayer();
  }

  Future<void> _initPlayer() async {
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music());

      _player = Player();
      _controller = VideoController(_player!);

      await _player!.open(Media(widget.file.path));
      await _player!.stream.duration.firstWhere((d) => d.inMilliseconds > 0);

      if (mounted) setState(() => _ready = true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _hasError = true;
          _errorMessage = e.toString();
        });
      }
    }
  }

  @override
  void dispose() {
    _player?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.kPlayerBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leadingWidth: 58,
        leading: Padding(
          padding: const EdgeInsets.only(left: 14),
          child: Center(
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppTheme.darkSurfaceLow,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.darkOutlineVariant),
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: AppTheme.darkOnSurface,
                  size: 16,
                ),
              ),
            ),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.file.displayTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.titleStyle(
                context,
                size: 14.5,
                color: AppTheme.darkOnSurface,
              ),
            ),
            Text(
              '${widget.file.extension.toUpperCase()} • ${widget.file.formattedSize}',
              style: AppTheme.monoStyle(
                context,
                size: 11,
                color: AppTheme.darkOnSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.darkPrimaryContainer,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: AppTheme.vermilion.withAlpha(110)),
            ),
            child: Text(
              widget.file.isVideo ? 'VIDEO' : 'AUDIO',
              style: AppTheme.monoStyle(
                context,
                size: 10,
                weight: FontWeight.w700,
                color: AppTheme.vermilionSoftDark,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(child: Center(child: _buildBody())),
    );
  }

  Widget _buildBody() {
    if (_hasError) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppTheme.darkSurfaceLow,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.kErrorRed.withAlpha(120)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                color: AppTheme.kErrorRed,
                size: 32,
              ),
              const SizedBox(height: 12),
              Text(
                _errorMessage,
                textAlign: TextAlign.center,
                style: AppTheme.bodyStyle(
                  context,
                  size: 13.5,
                  color: AppTheme.darkOnSurface,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (!_ready || _controller == null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              valueColor: AlwaysStoppedAnimation(AppTheme.vermilion),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'INITIALIZING PLAYBACK...',
            style: AppTheme.monoStyle(
              context,
              size: 11,
              color: AppTheme.darkOnSurfaceVariant,
            ),
          ),
        ],
      );
    }

    if (widget.file.isVideo) {
      return AspectRatio(
        aspectRatio: 16 / 9,
        child: Video(
          controller: _controller!,
          controls: AdaptiveVideoControls,
        ),
      );
    }

    final thumbUrl = widget.file.metadata?.thumbnailUrl;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 220,
            height: 220,
            decoration: BoxDecoration(
              color: AppTheme.darkSurfaceLow,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.darkOutlineVariant, width: 1),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(19),
              child: thumbUrl != null && thumbUrl.isNotEmpty
                  ? Image.network(
                      thumbUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const Center(
                        child: MunDownLogoMark(size: 80, showContainer: false),
                      ),
                    )
                  : const Center(
                      child: MunDownLogoMark(size: 80, showContainer: false),
                    ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            widget.file.displayTitle,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.displayStyle(
              context,
              size: 19,
              color: AppTheme.darkOnSurface,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${widget.file.displayAuthor} • ${widget.file.formattedSize}',
            style: AppTheme.monoStyle(
              context,
              size: 11.5,
              color: AppTheme.darkOnSurfaceVariant,
            ),
          ),
          const SizedBox(height: 26),
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              height: 110,
              child: Video(
                controller: _controller!,
                controls: AdaptiveVideoControls,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
