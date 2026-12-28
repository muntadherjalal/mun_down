import 'dart:io';
import 'dart:ui';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../../../../core/themes/app_theme.dart';
import '../../../../core/widgets/mundown_logo_mark.dart';
import '../../domain/entities/downloaded_file_info.dart';

/// Apple Music-inspired blurred-artwork audio player & cinema video player.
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
    final isVideo = widget.file.isVideo;

    return Scaffold(
      backgroundColor: AppTheme.kPlayerBg,
      extendBodyBehindAppBar: !isVideo,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leadingWidth: 60,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Center(
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withAlpha(26),
                  border: Border.all(color: Colors.white.withAlpha(46)),
                ),
                child: const Icon(
                  CupertinoIcons.chevron_down,
                  color: Colors.white,
                  size: 20,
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
                size: 15,
                color: Colors.white,
              ),
            ),
            Text(
              '${widget.file.extension.toUpperCase()} • ${widget.file.formattedSize}',
              style: AppTheme.monoStyle(
                context,
                size: 12,
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(child: Center(child: _buildBody())),
    );
  }

  Widget _buildBody() {
    if (_hasError) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: AppTheme.darkSurfaceLow,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppTheme.kErrorRed.withAlpha(110)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                color: AppTheme.kErrorRed,
                size: 36,
              ),
              const SizedBox(height: 12),
              Text(
                _errorMessage,
                textAlign: TextAlign.center,
                style: AppTheme.bodyStyle(
                  context,
                  size: 14,
                  color: Colors.white,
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
            width: 32,
            height: 32,
            child: CircularProgressIndicator(
              strokeWidth: 2.6,
              valueColor: AlwaysStoppedAnimation(AppTheme.roseCrimson),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Preparing player…',
            style: AppTheme.bodyStyle(
              context,
              size: 14,
              color: Colors.white70,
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
    return Stack(
      fit: StackFit.expand,
      children: [
        if (thumbUrl != null && thumbUrl.isNotEmpty)
          ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 48, sigmaY: 48),
            child: Opacity(
              opacity: 0.36,
              child: Image.network(
                thumbUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          )
        else
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, -0.25),
                radius: 1.0,
                colors: [
                  AppTheme.roseCrimson.withAlpha(90),
                  AppTheme.kPlayerBg,
                ],
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Hero(
                tag: 'media_art_${widget.file.path}',
                child: Container(
                  width: 240,
                  height: 240,
                  decoration: ShapeDecoration(
                    shape: ContinuousRectangleBorder(
                      borderRadius: BorderRadius.circular(56),
                    ),
                    shadows: [
                      BoxShadow(
                        color: AppTheme.roseCrimson.withAlpha(110),
                        blurRadius: 42,
                        offset: const Offset(0, 18),
                      ),
                    ],
                  ),
                  child: ClipPath(
                    clipper: ShapeBorderClipper(
                      shape: ContinuousRectangleBorder(
                        borderRadius: BorderRadius.circular(56),
                      ),
                    ),
                    child: thumbUrl != null && thumbUrl.isNotEmpty
                        ? Image.network(
                            thumbUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const Center(
                              child: MunDownLogoMark(size: 110),
                            ),
                          )
                        : Container(
                            color: AppTheme.darkSurfaceLow,
                            child: const Center(
                              child: MunDownLogoMark(size: 110),
                            ),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Text(
                widget.file.displayTitle,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.displayStyle(
                  context,
                  size: 21,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${widget.file.displayAuthor} • ${widget.file.formattedSize}',
                style: AppTheme.bodyStyle(
                  context,
                  size: 13.5,
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 28),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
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
        ),
      ],
    );
  }
}
