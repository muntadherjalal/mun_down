import 'dart:io';
import 'dart:ui';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../../../../core/themes/app_theme.dart';
import '../../domain/entities/downloaded_file_info.dart';

/// Plays downloaded video or audio using media_kit (libmpv) inside a refined
/// Cyber Glass cinema & audio showcase shell.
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
          _ready = false;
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
          _ready = false;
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

      await _player!.stream.duration.firstWhere(
        (d) => d.inMilliseconds > 0,
      );

      if (mounted) setState(() => _ready = true);
    } catch (e) {
      _setError(e.toString());
    }
  }

  void _setError(String msg) {
    if (mounted) {
      setState(() {
        _hasError = true;
        _errorMessage = msg;
      });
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
    final accent = isVideo ? AppTheme.neonPurple : AppTheme.neonCyan;

    return Scaffold(
      backgroundColor: AppTheme.kPlayerBg,
      extendBodyBehindAppBar: !isVideo,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leadingWidth: 58,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Center(
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppTheme.kOnGradient.withAlpha(20),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.kOnGradient.withAlpha(32),
                  ),
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: AppTheme.kOnGradient,
                  size: 18,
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
              style: const TextStyle(
                color: AppTheme.kOnGradient,
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (widget.file.displayAuthor != 'Unknown Author')
              Text(
                widget.file.displayAuthor,
                style: TextStyle(
                  color: AppTheme.kOnGradient.withAlpha(150),
                  fontSize: 11.5,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 14),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: accent.withAlpha(34),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: accent.withAlpha(110)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isVideo
                      ? Icons.videocam_rounded
                      : Icons.audiotrack_rounded,
                  color: accent,
                  size: 14,
                ),
                const SizedBox(width: 5),
                Text(
                  widget.file.extension.toUpperCase(),
                  style: TextStyle(
                    color: accent,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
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
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppTheme.kSurface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppTheme.kErrorRed.withAlpha(90)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.kErrorRed.withAlpha(30),
                ),
                child: const Icon(
                  Icons.error_outline_rounded,
                  color: AppTheme.kErrorRed,
                  size: 30,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                _errorMessage,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppTheme.kOnGradient.withAlpha(210),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  height: 1.4,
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
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.neonCyan.withAlpha(22),
              border: Border.all(color: AppTheme.neonCyan.withAlpha(80)),
            ),
            child: const Center(
              child: SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 2.8,
                  valueColor: AlwaysStoppedAnimation(AppTheme.neonCyan),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Preparing player…',
            style: TextStyle(
              color: AppTheme.kOnGradient.withAlpha(165),
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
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

    return _buildAudioShowcase();
  }

  Widget _buildAudioShowcase() {
    final thumbUrl = widget.file.metadata?.thumbnailUrl;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Ambient blurred backdrop
        if (thumbUrl != null && thumbUrl.isNotEmpty)
          ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
            child: Opacity(
              opacity: 0.28,
              child: Image.network(
                thumbUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Glowing cover art card
              Container(
                width: 210,
                height: 210,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  gradient: AppTheme.brandGradient,
                  border: Border.all(
                    color: AppTheme.neonCyan.withAlpha(110),
                    width: 1.4,
                  ),
                  boxShadow: AppTheme.neonGlow(
                    AppTheme.neonCyan,
                    intensity: 1.1,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(26.5),
                  child: thumbUrl != null && thumbUrl.isNotEmpty
                      ? Image.network(
                          thumbUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => _audioArtFallback(),
                        )
                      : _audioArtFallback(),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                widget.file.displayTitle,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppTheme.kOnGradient,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${widget.file.displayAuthor} • ${widget.file.formattedSize}',
                style: TextStyle(
                  color: AppTheme.kOnGradient.withAlpha(155),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 26),
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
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

  Widget _audioArtFallback() {
    return Container(
      decoration: const BoxDecoration(gradient: AppTheme.brandGradient),
      child: const Center(
        child: Icon(
          Icons.graphic_eq_rounded,
          color: AppTheme.kOnGradient,
          size: 74,
        ),
      ),
    );
  }
}
