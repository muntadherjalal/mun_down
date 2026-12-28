import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../../core/themes/app_theme.dart';
import '../../../../core/utils/youtube_extractor.dart';
import '../../../../core/widgets/widgets.dart';

/// iOS 26 Liquid Glass quality picker sheet with Rose-Crimson selection pills.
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
    final dark = AppTheme.isDark(context);

    return DraggableScrollableSheet(
      initialChildSize: 0.62,
      minChildSize: 0.35,
      maxChildSize: 0.88,
      builder: (_, scrollController) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
            child: Container(
              decoration: BoxDecoration(
                color: dark
                    ? const Color(0xE816121A)
                    : Colors.white.withAlpha(242),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(32),
                ),
                border: Border(
                  top: BorderSide(
                    color: dark
                        ? Colors.white.withAlpha(48)
                        : Colors.white,
                    width: 1.1,
                  ),
                ),
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 12, bottom: 6),
                    child: Container(
                      width: 40,
                      height: 4.5,
                      decoration: BoxDecoration(
                        color: AppTheme.onSurface(context).withAlpha(55),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  _buildTitle(),
                  Divider(color: AppTheme.hairline(context), height: 1),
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

  Widget _buildTitle() {
    final count = _streams?.length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 8, 22, 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Choose Quality',
                  style: AppTheme.displayStyle(context, size: 22),
                ),
                const SizedBox(height: 2),
                Text(
                  count != null
                      ? '$count formats available'
                      : 'Finding available formats...',
                  style: AppTheme.bodyStyle(
                    context,
                    size: 13,
                    color: AppTheme.dimText(context),
                  ),
                ),
              ],
            ),
          ),
          if (_streams == null && _error == null)
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                valueColor: AlwaysStoppedAnimation<Color>(
                  AppTheme.primary(context),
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
          child: Text(
            'Unable to load qualities:\n${_error.toString()}',
            textAlign: TextAlign.center,
            style: AppTheme.bodyStyle(
              context,
              size: 13.5,
              color: AppTheme.error(context),
            ),
          ),
        ),
      );
    }

    if (_streams == null) {
      return ListView(
        controller: scrollController,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        children: [
          _sectionLabel('Video'),
          for (var i = 0; i < 4; i++) const _SkeletonTile(),
          const SizedBox(height: 12),
          _sectionLabel('Audio Only'),
          for (var i = 0; i < 2; i++) const _SkeletonTile(),
        ],
      );
    }

    final videoStreams = _streams!.where((s) => !s.isAudioOnly).toList();
    var audioStreams = _streams!.where((s) => s.isAudioOnly).toList();
    if (audioStreams.length > 3) audioStreams = audioStreams.take(3).toList();

    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      children: [
        if (videoStreams.isNotEmpty) ...[
          _sectionLabel('Video'),
          ...videoStreams.reversed.map(
            (s) => _StreamTile(
              stream: s,
              icon: Icons.videocam_rounded,
              isSelected: _selectedStream == s,
              onTap: () => setState(() => _selectedStream = s),
            ),
          ),
        ],
        if (audioStreams.isNotEmpty) ...[
          const SizedBox(height: 14),
          _sectionLabel('Audio Only'),
          ...audioStreams.asMap().entries.map((entry) {
            final idx = entry.key;
            final s = entry.value;
            var audioLabel = 'High';
            if (idx == 1) audioLabel = 'Medium';
            if (idx == 2) audioLabel = 'Low';
            return _StreamTile(
              stream: s,
              customLabel: '$audioLabel Quality (${s.quality})',
              icon: Icons.music_note_rounded,
              isSelected: _selectedStream == s,
              onTap: () => setState(() => _selectedStream = s),
            );
          }),
        ],
      ],
    );
  }

  Widget _sectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 10, top: 4),
      child: Text(
        text,
        style: AppTheme.titleStyle(
          context,
          size: 13,
          weight: FontWeight.w600,
          color: AppTheme.dimText(context),
        ),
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
        border: Border(top: BorderSide(color: AppTheme.hairline(context))),
      ),
      child: CyberGradientButton(
        label: _streams == null
            ? 'Loading formats…'
            : _selectedStream != null
                ? 'Download ${_selectedStream!.quality}'
                : 'Download',
        icon: Icons.arrow_downward_rounded,
        loading: _streams == null && _error == null,
        height: 52,
        borderRadius: 999,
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
      margin: const EdgeInsets.only(bottom: 10),
      borderRadius: 18,
      elevated: false,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      child: const Row(
        children: [
          CyberShimmer(width: 40, height: 40, borderRadius: 12),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CyberShimmer(width: 130, height: 13, borderRadius: 6),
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
  final bool isSelected;
  final VoidCallback onTap;

  const _StreamTile({
    required this.stream,
    this.customLabel,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primary = AppTheme.primary(context);
    final dark = AppTheme.isDark(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: isSelected
              ? primary.withAlpha(dark ? 38 : 22)
              : (dark
                  ? Colors.white.withAlpha(14)
                  : Colors.black.withAlpha(8)),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? primary : AppTheme.hairline(context),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? primary
                          : (dark
                              ? Colors.white.withAlpha(18)
                              : Colors.black.withAlpha(10)),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      icon,
                      color: isSelected
                          ? Colors.white
                          : AppTheme.onSurface(context),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          customLabel ?? stream.label,
                          style: AppTheme.titleStyle(context, size: 15),
                        ),
                        if (stream.formattedSize.isNotEmpty || stream.needsMux)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Row(
                              children: [
                                if (stream.formattedSize.isNotEmpty)
                                  Text(
                                    stream.formattedSize,
                                    style: AppTheme.monoStyle(
                                      context,
                                      size: 12.5,
                                    ),
                                  ),
                                if (stream.needsMux) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 1.5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: primary.withAlpha(28),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      'HD Merge',
                                      style: AppTheme.titleStyle(
                                        context,
                                        size: 10.5,
                                        weight: FontWeight.w700,
                                        color: primary,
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
                  Icon(
                    isSelected
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: isSelected ? primary : AppTheme.dimText(context),
                    size: 22,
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
