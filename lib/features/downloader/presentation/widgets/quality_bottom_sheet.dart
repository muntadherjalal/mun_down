import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../../core/themes/app_theme.dart';
import '../../../../core/utils/youtube_extractor.dart';
import '../../../../core/widgets/widgets.dart';

/// A sleek Cyber Glass bottom sheet that displays available YouTube stream qualities.
///
/// Opens immediately with animated shimmer skeletons while [streamsFuture] is
/// pending, then smoothly reveals grouped Video & Audio options.
class QualityBottomSheet extends StatefulWidget {
  final Future<List<StreamOption>> streamsFuture;

  const QualityBottomSheet({super.key, required this.streamsFuture});

  @override
  State<QualityBottomSheet> createState() => _QualityBottomSheetState();
}

class _QualityBottomSheetState extends State<QualityBottomSheet> {
  StreamOption? _selectedStream;
  List<StreamOption>? _streams;
  Object? _error;

  @override
  void initState() {
    super.initState();
    widget.streamsFuture.then((streams) {
      if (!mounted) return;
      setState(() {
        _streams = streams;
        final videos = streams.where((s) => !s.isAudioOnly).toList();
        if (videos.isNotEmpty) {
          _selectedStream = videos.last;
        } else if (streams.isNotEmpty) {
          _selectedStream = streams.first;
        }
      });
    }).catchError((e) {
      if (!mounted) return;
      setState(() => _error = e);
    });
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.35,
      maxChildSize: 0.88,
      builder: (_, scrollController) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.background(context).withAlpha(242),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
                border: Border(
                  top: BorderSide(
                    color: AppTheme.accentCyan(context).withAlpha(80),
                    width: 1.2,
                  ),
                ),
              ),
              child: Column(
                children: [
                  _buildHandle(),
                  _buildTitle(),
                  Divider(color: AppTheme.divider(context), height: 1),
                  Expanded(child: _buildBody(scrollController)),
                  _buildDownloadButton(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHandle() {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 6),
      child: Container(
        width: 44,
        height: 4,
        decoration: BoxDecoration(
          gradient: AppTheme.brandGradient,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }

  Widget _buildTitle() {
    final count = _streams?.length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(11),
              gradient: LinearGradient(
                colors: [
                  AppTheme.neonPurple.withAlpha(48),
                  AppTheme.neonCyan.withAlpha(38),
                ],
              ),
              border: Border.all(
                color: AppTheme.accentCyan(context).withAlpha(85),
              ),
            ),
            child: ShaderMask(
              shaderCallback: (r) => AppTheme.brandGradient.createShader(r),
              child: const Icon(
                Icons.high_quality_rounded,
                color: AppTheme.kOnGradient,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Select Quality',
                style: TextStyle(
                  color: AppTheme.onSurface(context),
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                ),
              ),
              Text(
                count != null
                    ? '$count format${count == 1 ? '' : 's'} available'
                    : 'Analyzing available formats...',
                style: TextStyle(
                  color: AppTheme.dimText(context),
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
          const Spacer(),
          if (_streams == null && _error == null)
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                valueColor: AlwaysStoppedAnimation<Color>(
                  AppTheme.accentCyan(context),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBody(ScrollController scrollController) {
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: GlassCard(
            accentColor: AppTheme.kErrorRed,
            padding: const EdgeInsets.all(18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  color: AppTheme.kErrorRed,
                  size: 32,
                ),
                const SizedBox(height: 10),
                Text(
                  'Failed to load qualities\n${_error.toString()}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppTheme.onSurface(context),
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_streams == null) {
      return ListView(
        controller: scrollController,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        children: [
          _sectionLabel('VIDEO STREAMS'),
          for (var i = 0; i < 4; i++) const _SkeletonTile(),
          const SizedBox(height: 12),
          _sectionLabel('AUDIO ONLY'),
          for (var i = 0; i < 2; i++) const _SkeletonTile(),
        ],
      );
    }

    final videoStreams = _streams!.where((s) => !s.isAudioOnly).toList();
    var audioStreams = _streams!.where((s) => s.isAudioOnly).toList();
    if (audioStreams.length > 3) audioStreams = audioStreams.take(3).toList();

    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      children: [
        if (videoStreams.isNotEmpty) ...[
          _sectionLabel('VIDEO STREAMS', count: videoStreams.length),
          ...videoStreams.reversed.map(
            (s) => _StreamTile(
              stream: s,
              icon: Icons.videocam_rounded,
              accentColor: AppTheme.neonPurple,
              isSelected: _selectedStream == s,
              onTap: () => setState(() => _selectedStream = s),
            ),
          ),
        ],
        if (audioStreams.isNotEmpty) ...[
          const SizedBox(height: 14),
          _sectionLabel('AUDIO ONLY', count: audioStreams.length),
          ...audioStreams.asMap().entries.map((entry) {
            final idx = entry.key;
            final s = entry.value;
            var audioLabel = 'High';
            if (idx == 1) audioLabel = 'Medium';
            if (idx == 2) audioLabel = 'Low';
            return _StreamTile(
              stream: s,
              customLabel: '$audioLabel Quality (${s.quality})',
              icon: Icons.audiotrack_rounded,
              accentColor: AppTheme.neonCyan,
              isSelected: _selectedStream == s,
              onTap: () => setState(() => _selectedStream = s),
            );
          }),
        ],
      ],
    );
  }

  Widget _sectionLabel(String text, {int? count}) {
    final cyan = AppTheme.accentCyan(context);
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 10, top: 4),
      child: Row(
        children: [
          Text(
            text,
            style: TextStyle(
              color: cyan,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.4,
            ),
          ),
          if (count != null) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
              decoration: BoxDecoration(
                color: cyan.withAlpha(25),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  color: cyan,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDownloadButton() {
    final enabled = _selectedStream != null;
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        14,
        20,
        MediaQuery.of(context).padding.bottom + 18,
      ),
      decoration: BoxDecoration(
        color: AppTheme.surface(context).withAlpha(235),
        border: Border(
          top: BorderSide(color: AppTheme.divider(context)),
        ),
      ),
      child: CyberGradientButton(
        label: _streams == null
            ? 'Fetching qualities…'
            : _selectedStream != null
                ? 'Download ${_selectedStream!.quality}'
                : 'Download',
        icon: Icons.download_rounded,
        loading: _streams == null && _error == null,
        height: 52,
        borderRadius: 15,
        onPressed: enabled ? () => Navigator.pop(context, _selectedStream) : null,
      ),
    );
  }
}

class _SkeletonTile extends StatelessWidget {
  const _SkeletonTile();

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 8),
      borderRadius: 15,
      elevated: false,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      child: const Row(
        children: [
          CyberShimmer(width: 40, height: 40, borderRadius: 11),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CyberShimmer(width: 135, height: 13, borderRadius: 6),
                SizedBox(height: 8),
                CyberShimmer(width: 72, height: 10, borderRadius: 5),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StreamTile extends StatelessWidget {
  final StreamOption stream;
  final String? customLabel;
  final IconData icon;
  final Color accentColor;
  final bool isSelected;
  final VoidCallback onTap;

  const _StreamTile({
    required this.stream,
    this.customLabel,
    required this.icon,
    required this.accentColor,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppTheme.isDark(context);
    final cyan = AppTheme.accentCyan(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isSelected
              ? accentColor.withAlpha(isDark ? 34 : 22)
              : AppTheme.surface(context),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isSelected ? accentColor : AppTheme.glassBorder(context),
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: isSelected
              ? AppTheme.cardShadow(
                  context,
                  accentGlow: accentColor,
                  glowAlpha: 0.16,
                )
              : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(15),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(11),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          accentColor.withAlpha(50),
                          accentColor.withAlpha(20),
                        ],
                      ),
                    ),
                    child: Icon(icon, color: accentColor, size: 20),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          customLabel ?? stream.label,
                          style: TextStyle(
                            color: AppTheme.onSurface(context),
                            fontSize: 14,
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w600,
                          ),
                        ),
                        if (stream.formattedSize.isNotEmpty || stream.needsMux)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Row(
                              children: [
                                if (stream.formattedSize.isNotEmpty)
                                  Text(
                                    stream.formattedSize,
                                    style: TextStyle(
                                      color: AppTheme.dimText(context),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                if (stream.needsMux) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: cyan.withAlpha(26),
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                        color: cyan.withAlpha(80),
                                      ),
                                    ),
                                    child: Text(
                                      'HD MERGE',
                                      style: TextStyle(
                                        color: cyan,
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.5,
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
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected ? accentColor : Colors.transparent,
                      border: Border.all(
                        color: isSelected
                            ? accentColor
                            : AppTheme.glassBorder(context),
                        width: 1.5,
                      ),
                    ),
                    child: isSelected
                        ? const Icon(
                            Icons.check_rounded,
                            color: AppTheme.kOnGradient,
                            size: 14,
                          )
                        : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
