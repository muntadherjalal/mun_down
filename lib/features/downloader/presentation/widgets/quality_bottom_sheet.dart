import 'package:flutter/material.dart';

import '../../../../core/themes/app_theme.dart';
import '../../../../core/utils/youtube_extractor.dart';
import '../../../../core/widgets/widgets.dart';

/// Industrial studio quality picker bottom sheet with instant shimmer skeletons
/// and crisp Vermilion selection states.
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
        return Container(
          decoration: BoxDecoration(
            color: AppTheme.background(context),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border(
              top: BorderSide(color: AppTheme.hairline(context), width: 1),
            ),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 6),
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.hairline(context),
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
        );
      },
    );
  }

  Widget _buildTitle() {
    final count = _streams?.length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: Row(
        children: [
          const MunDownLogoMark(size: 32),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Select Quality',
                  style: AppTheme.displayStyle(context, size: 18),
                ),
                Text(
                  count != null
                      ? '$count FORMATS AVAILABLE'
                      : 'SCANNING STREAMS...',
                  style: AppTheme.monoStyle(context, size: 10.5),
                ),
              ],
            ),
          ),
          if (_streams == null && _error == null)
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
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
          child: GlassCard(
            accentColor: AppTheme.error(context),
            borderAlpha: 0.6,
            padding: const EdgeInsets.all(18),
            child: Text(
              'Failed to load qualities\n${_error.toString()}',
              textAlign: TextAlign.center,
              style: AppTheme.bodyStyle(
                context,
                size: 13,
                color: AppTheme.error(context),
              ),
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
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      children: [
        if (videoStreams.isNotEmpty) ...[
          _sectionLabel('VIDEO STREAMS', count: videoStreams.length),
          ...videoStreams.reversed.map(
            (s) => _StreamTile(
              stream: s,
              icon: Icons.videocam_outlined,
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
              icon: Icons.graphic_eq_rounded,
              isSelected: _selectedStream == s,
              onTap: () => setState(() => _selectedStream = s),
            );
          }),
        ],
      ],
    );
  }

  Widget _sectionLabel(String text, {int? count}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            text,
            style: AppTheme.titleStyle(
              context,
              size: 11.5,
              weight: FontWeight.w700,
              color: AppTheme.dimText(context),
              letterSpacing: 1.0,
            ),
          ),
          if (count != null)
            Text(
              '$count',
              style: AppTheme.monoStyle(context, size: 11),
            ),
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
        MediaQuery.of(context).padding.bottom + 16,
      ),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLow(context),
        border: Border(top: BorderSide(color: AppTheme.hairline(context))),
      ),
      child: CyberGradientButton(
        label: _streams == null
            ? 'Fetching qualities…'
            : _selectedStream != null
                ? 'Capture ${_selectedStream!.quality}'
                : 'Capture',
        icon: Icons.download_rounded,
        loading: _streams == null && _error == null,
        height: 48,
        borderRadius: 12,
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
      borderRadius: 12,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: const Row(
        children: [
          CyberShimmer(width: 38, height: 38, borderRadius: 9),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CyberShimmer(width: 130, height: 13, borderRadius: 5),
                SizedBox(height: 7),
                CyberShimmer(width: 72, height: 10, borderRadius: 4),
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

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.primaryContainer(context)
              : AppTheme.surfaceLow(context),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? primary : AppTheme.hairline(context),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppTheme.surface(context),
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(color: AppTheme.hairline(context)),
                    ),
                    child: Icon(
                      icon,
                      color: isSelected ? primary : AppTheme.onSurface(context),
                      size: 19,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          customLabel ?? stream.label,
                          style: AppTheme.titleStyle(context, size: 14),
                        ),
                        if (stream.formattedSize.isNotEmpty || stream.needsMux)
                          Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: Row(
                              children: [
                                if (stream.formattedSize.isNotEmpty)
                                  Text(
                                    stream.formattedSize,
                                    style: AppTheme.monoStyle(
                                      context,
                                      size: 11.5,
                                    ),
                                  ),
                                if (stream.needsMux) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 1.5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppTheme.surface(context),
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(
                                        color: primary.withAlpha(110),
                                      ),
                                    ),
                                    child: Text(
                                      'HD MUX',
                                      style: AppTheme.monoStyle(
                                        context,
                                        size: 9.5,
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
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected ? primary : Colors.transparent,
                      border: Border.all(
                        color: isSelected ? primary : AppTheme.hairline(context),
                        width: 1.5,
                      ),
                    ),
                    child: isSelected
                        ? Icon(
                            Icons.check_rounded,
                            color: AppTheme.onPrimary(context),
                            size: 13,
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
