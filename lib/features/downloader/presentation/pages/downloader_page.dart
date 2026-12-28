import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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
                  const CyberPageHeader(title: 'Downloads'),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 260),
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
