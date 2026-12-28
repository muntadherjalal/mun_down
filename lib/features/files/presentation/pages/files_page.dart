import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:open_filex/open_filex.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/themes/app_theme.dart';
import '../../../../core/utils/biometric_helper.dart';
import '../../../../core/utils/file_manager.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../injection_container.dart';
import '../../../downloader/presentation/bloc/downloader_bloc.dart';
import '../../domain/entities/downloaded_file_info.dart';
import '../bloc/bloc.dart';
import '../widgets/video_player_view.dart';
import '../widgets/widgets.dart';

enum LibraryFilter { all, video, audio }

enum ViewMode { list, grid }

/// Apple Music × iOS 26 Liquid Glass Media Library defaulting to full-bleed
/// poster Grid view with frosted Face ID Vault cards.
class FilesPage extends StatefulWidget {
  final VoidCallback? onRefreshRequested;
  final VoidCallback? onBrowseTap;

  const FilesPage({
    super.key,
    this.onRefreshRequested,
    this.onBrowseTap,
  });

  @override
  State<FilesPage> createState() => FilesPageState();
}

class FilesPageState extends State<FilesPage>
    with AutomaticKeepAliveClientMixin {
  List<DownloadedFileInfo> _files = [];
  bool _loading = true;

  LibraryFilter _currentFilter = LibraryFilter.all;
  ViewMode _viewMode = ViewMode.grid;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _loadFiles();
  }

  Future<void> refreshFiles() => _loadFiles();

  Future<void> _loadFiles() async {
    if (mounted) setState(() => _loading = true);
    final files = await FileManager.scanFiles();
    if (mounted) {
      setState(() {
        _files = files;
        _loading = false;
      });
    }
  }

  String _formatTotalSize() {
    final total = _files.fold<int>(0, (sum, f) => sum + f.sizeBytes);
    if (total <= 0) return '0 B';
    if (total < 1024 * 1024) return '${(total / 1024).toStringAsFixed(1)} KB';
    if (total < 1024 * 1024 * 1024) {
      return '${(total / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(total / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  Future<bool> _ensureUnlocked(
    DownloadedFileInfo file,
    Set<String> lockedFiles,
  ) async {
    if (!lockedFiles.contains(file.path)) return true;
    final ok = await BiometricHelper.authenticate(
      reason: 'Authenticate to unlock "${file.displayTitle}"',
    );
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Authentication failed',
            style: AppTheme.bodyStyle(
              context,
              size: 13.5,
              color: AppTheme.error(context),
            ),
          ),
        ),
      );
    }
    return ok;
  }

  Future<void> _openFile(
    DownloadedFileInfo file,
    Set<String> lockedFiles,
  ) async {
    if (!await _ensureUnlocked(file, lockedFiles)) return;

    if (file.isVideo || file.isAudio) {
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => VideoPlayerView(file: file)),
      );
    } else {
      await OpenFilex.open(file.path);
    }
  }

  Future<void> _shareFile(
    DownloadedFileInfo file,
    Set<String> lockedFiles,
  ) async {
    if (!await _ensureUnlocked(file, lockedFiles)) return;
    await Share.shareXFiles([XFile(file.path)]);
  }

  void _toggleLock(
    BuildContext context,
    DownloadedFileInfo file,
    Set<String> lockedFiles,
  ) {
    context.read<FilesBloc>().add(ToggleFileLockEvent(file.path));
    final isNowLocked = !lockedFiles.contains(file.path);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 2),
        content: Row(
          children: [
            Icon(
              isNowLocked
                  ? CupertinoIcons.lock_fill
                  : CupertinoIcons.lock_open_fill,
              color: AppTheme.primary(context),
              size: 18,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                isNowLocked
                    ? '${file.displayTitle} moved to Vault'
                    : '${file.displayTitle} unlocked',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.bodyStyle(
                  context,
                  size: 13.5,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteFile(
    DownloadedFileInfo file,
    Set<String> lockedFiles,
  ) async {
    final confirmed = await _showDeleteDialog(file.displayTitle);
    if (confirmed == true) {
      final ok = await FileManager.deleteFile(file.path);
      if (ok && mounted) {
        if (lockedFiles.contains(file.path)) {
          context.read<FilesBloc>().add(ToggleFileLockEvent(file.path));
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${file.displayTitle} deleted',
              style: AppTheme.bodyStyle(
                context,
                size: 13.5,
                color: Colors.white,
              ),
            ),
          ),
        );
        _loadFiles();
      }
    }
  }

  Future<bool?> _showDeleteDialog(String name) {
    return showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(
          'Delete File',
          style: AppTheme.displayStyle(dialogCtx, size: 20),
        ),
        content: RichText(
          text: TextSpan(
            style: AppTheme.bodyStyle(
              dialogCtx,
              size: 14,
              color: AppTheme.dimText(dialogCtx),
            ),
            children: [
              const TextSpan(text: 'Permanently delete '),
              TextSpan(
                text: name,
                style: AppTheme.titleStyle(dialogCtx, size: 14),
              ),
              const TextSpan(text: '? This cannot be undone.'),
            ],
          ),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: Text(
              'Cancel',
              style: AppTheme.titleStyle(
                dialogCtx,
                size: 14,
                color: AppTheme.dimText(dialogCtx),
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogCtx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.error(dialogCtx),
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    List<DownloadedFileInfo> displayedFiles = _files;
    if (_currentFilter == LibraryFilter.video) {
      displayedFiles = _files.where((f) => f.isVideo).toList();
    } else if (_currentFilter == LibraryFilter.audio) {
      displayedFiles = _files.where((f) => f.isAudio).toList();
    }

    return BlocProvider(
      create: (_) => sl<FilesBloc>()..add(LoadLockedFilesEvent()),
      child: BlocBuilder<FilesBloc, FilesState>(
        builder: (context, state) {
          final lockedFiles =
              state is FilesLoaded ? state.lockedFiles : <String>{};
          final subtitle = _loading
              ? null
              : '${_files.length} item${_files.length == 1 ? '' : 's'} • ${_formatTotalSize()}';

          return BlocListener<DownloaderBloc, DownloaderState>(
            listener: (context, downloaderState) {
              if (downloaderState is DownloaderCompletedState) {
                _loadFiles();
              }
            },
            child: Scaffold(
              body: AmbientBackground(
                child: SafeArea(
                  bottom: false,
                  child: Column(
                    children: [
                      CyberPageHeader(
                        title: 'Library',
                        subtitle: subtitle,
                        trailing: IconButton(
                          onPressed: _loadFiles,
                          icon: Icon(
                            CupertinoIcons.refresh,
                            color: AppTheme.dimText(context),
                            size: 20,
                          ),
                          tooltip: 'Refresh',
                        ),
                      ),
                      FilesControlBar(
                        currentFilter: _currentFilter,
                        onFilterChanged: (filter) =>
                            setState(() => _currentFilter = filter),
                        viewMode: _viewMode,
                        onViewModeChanged: (mode) =>
                            setState(() => _viewMode = mode),
                      ),
                      Expanded(
                        child: _loading
                            ? Center(
                                child: CircularProgressIndicator(
                                  color: AppTheme.primary(context),
                                ),
                              )
                            : displayedFiles.isEmpty
                                ? EmptyFilesWidget(
                                    onBrowseTap: widget.onBrowseTap,
                                  )
                                : _buildFileList(
                                    displayedFiles,
                                    lockedFiles,
                                    context,
                                  ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFileList(
    List<DownloadedFileInfo> displayedFiles,
    Set<String> lockedFiles,
    BuildContext context,
  ) {
    return RefreshIndicator(
      color: AppTheme.primary(context),
      backgroundColor: AppTheme.surfaceLow(context),
      onRefresh: _loadFiles,
      child: _viewMode == ViewMode.grid
          ? GridView.builder(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              padding: const EdgeInsets.fromLTRB(20, 2, 20, 118),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: 0.96,
              ),
              itemCount: displayedFiles.length,
              itemBuilder: (context, index) {
                final file = displayedFiles[index];
                final isLocked = lockedFiles.contains(file.path);
                return FileGridCard(
                  file: file,
                  isLocked: isLocked,
                  onOpen: () => _openFile(file, lockedFiles),
                  onShare: () => _shareFile(file, lockedFiles),
                  onLock: () => _toggleLock(context, file, lockedFiles),
                  onDelete: () => _deleteFile(file, lockedFiles),
                );
              },
            )
          : ListView.separated(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              padding: const EdgeInsets.fromLTRB(20, 2, 20, 118),
              itemCount: displayedFiles.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final file = displayedFiles[index];
                final isLocked = lockedFiles.contains(file.path);
                return FileListCard(
                  file: file,
                  isLocked: isLocked,
                  onOpen: () => _openFile(file, lockedFiles),
                  onShare: () => _shareFile(file, lockedFiles),
                  onLock: () => _toggleLock(context, file, lockedFiles),
                  onDelete: () => _deleteFile(file, lockedFiles),
                );
              },
            ),
    );
  }
}
