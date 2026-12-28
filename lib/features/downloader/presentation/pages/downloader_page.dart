import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/themes/app_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../bloc/downloader_bloc.dart';
import '../widgets/widgets.dart';

class DownloaderPage extends StatefulWidget {
  final VoidCallback? onBrowseTap;

  const DownloaderPage({super.key, this.onBrowseTap});

  @override
  State<DownloaderPage> createState() => _DownloaderPageState();
}

class _DownloaderPageState extends State<DownloaderPage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  Widget _buildStatusPill(BuildContext context, DownloaderState state) {
    final (String label, Color dotColor) = switch (state) {
      DownloaderFetchingState() => ('RESOLVING', AppTheme.primary(context)),
      DownloaderProgressState() => (
          '${(state.entity.progress * 100).round()}% ACTIVE',
          AppTheme.primary(context),
        ),
      DownloaderPausedState() => ('PAUSED', AppTheme.warning(context)),
      DownloaderCompletedState() => ('SAVED', AppTheme.success(context)),
      DownloaderFailedState() => ('ERROR', AppTheme.error(context)),
      _ => ('STANDBY', AppTheme.dimText(context)),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLow(context),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppTheme.hairline(context)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(shape: BoxShape.circle, color: dotColor),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppTheme.monoStyle(
              context,
              size: 10.5,
              weight: FontWeight.w600,
              color: AppTheme.dimText(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStateContent(BuildContext context, DownloaderState state) {
    if (state is DownloaderInitialState) {
      return DownloadEmptyView(
        key: const ValueKey('empty'),
        onBrowseTap: widget.onBrowseTap,
        onPasteUrl: (url) =>
            context.read<DownloaderBloc>().add(StartDownloadEvent(url: url)),
      );
    }
    if (state is DownloaderFetchingState) {
      return const DownloadFetchingCard(key: ValueKey('fetching'));
    }
    if (state is DownloaderProgressState) {
      return DownloadActiveCard(
        key: const ValueKey('progress'),
        entity: state.entity,
        isPaused: false,
        onPrimaryAction: () =>
            context.read<DownloaderBloc>().add(const PauseDownloadEvent()),
        onCancel: () =>
            context.read<DownloaderBloc>().add(const ResetDownloaderEvent()),
      );
    }
    if (state is DownloaderPausedState) {
      return DownloadActiveCard(
        key: const ValueKey('paused'),
        entity: state.entity,
        isPaused: true,
        onPrimaryAction: () =>
            context.read<DownloaderBloc>().add(const ResumeDownloadEvent()),
        onCancel: () =>
            context.read<DownloaderBloc>().add(const ResetDownloaderEvent()),
      );
    }
    if (state is DownloaderCompletedState) {
      return DownloadCompletedCard(
        key: const ValueKey('completed'),
        entity: state.entity,
        onDismiss: () =>
            context.read<DownloaderBloc>().add(const ResetDownloaderEvent()),
      );
    }
    if (state is DownloaderFailedState) {
      return DownloadFailedCard(
        key: const ValueKey('failed'),
        failure: state.failure,
        onDismiss: () =>
            context.read<DownloaderBloc>().add(const ResetDownloaderEvent()),
      );
    }
    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      body: AmbientBackground(
        child: SafeArea(
          bottom: false,
          child: BlocBuilder<DownloaderBloc, DownloaderState>(
            builder: (context, state) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CyberPageHeader(
                    title: 'Downloads',
                    trailing: _buildStatusPill(context, state),
                  ),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: _buildStateContent(context, state),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
