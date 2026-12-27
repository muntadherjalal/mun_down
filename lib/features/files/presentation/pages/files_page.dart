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

/// Displays downloaded files with Share, Open, Lock, and Delete actions.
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
  ViewMode _viewMode = ViewMode.list;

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
    if (total <= 0) return '';
    if (total < 1024 * 1024) return '${(total / 1024).toStringAsFixed(1)} KB';
    if (total < 1024 * 1024 * 1024) {
      return '${(total / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(total / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  // ── Biometric gate ──────────────────────────────────────────

  Future<bool> _ensureUnlocked(
    DownloadedFileInfo file,
    Set<String> lockedFiles,
  ) async {
    if (!lockedFiles.contains(file.path)) return true;
    final ok = await BiometricHelper.authenticate(
      reason: 'Authenticate to access "${file.displayTitle}"',
    );
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Authentication failed',
            style: TextStyle(color: AppTheme.kErrorRed, fontSize: 13),
          ),
        ),
      );
    }
    return ok;
  }

  // ── Actions ─────────────────────────────────────────────────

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
    final accent = isNowLocked
        ? AppTheme.kWarningAmber
        : AppTheme.accentCyan(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 2),
        content: Row(
          children: [
            Icon(
              isNowLocked ? Icons.lock_rounded : Icons.lock_open_rounded,
              color: accent,
              size: 18,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                isNowLocked
                    ? '${file.displayTitle} locked — biometric required'
                    : '${file.displayTitle} unlocked',
                style: TextStyle(color: accent, fontSize: 13),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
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
              style: TextStyle(
                color: AppTheme.accentCyan(context),
                fontSize: 13,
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
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.kErrorRed.withAlpha(28),
                border: Border.all(color: AppTheme.kErrorRed.withAlpha(90)),
              ),
              child: const Icon(
                Icons.delete_rounded,
                color: AppTheme.kErrorRed,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Delete File',
              style: TextStyle(
                color: AppTheme.onSurface(dialogCtx),
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        content: RichText(
          text: TextSpan(
            style: TextStyle(
              color: AppTheme.dimText(dialogCtx),
              fontSize: 14,
              height: 1.45,
            ),
            children: [
              const TextSpan(text: 'Are you sure you want to delete '),
              TextSpan(
                text: name,
                style: TextStyle(
                  color: AppTheme.onSurface(dialogCtx),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const TextSpan(text: '? This action cannot be undone.'),
            ],
          ),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: Text(
              'Cancel',
              style: TextStyle(color: AppTheme.dimText(dialogCtx)),
            ),
          ),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(dialogCtx, true),
            icon: const Icon(Icons.delete_rounded, size: 17),
            label: const Text('Delete'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.kErrorRed,
              foregroundColor: AppTheme.kOnGradient,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(11),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            ),
          ),
        ],
      ),
    );
  }

  // ── Build ───────────────────────────────────────────────────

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
          final totalSize = _formatTotalSize();
          final subtitle = _loading
              ? null
              : '${_files.length} file${_files.length == 1 ? '' : 's'}'
                  '${totalSize.isNotEmpty ? ' • $totalSize' : ''}'
                  '${lockedFiles.isNotEmpty ? ' • ${lockedFiles.length} locked' : ''}';

          return BlocListener<DownloaderBloc, DownloaderState>(
            listener: (context, downloaderState) {
              if (downloaderState is DownloaderCompletedState) {
                _loadFiles();
              }
            },
            child: Scaffold(
              body: AmbientBackground(
                child: SafeArea(
                  child: Column(
                    children: [
                      CyberPageHeader(
                        icon: Icons.video_library_rounded,
                        title: 'Library',
                        subtitle: subtitle,
                        trailing: Material(
                          color: AppTheme.surface(context),
                          borderRadius: BorderRadius.circular(11),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(11),
                            onTap: _loadFiles,
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(11),
                                border: Border.all(
                                  color: AppTheme.glassBorder(context),
                                ),
                              ),
                              child: Icon(
                                Icons.refresh_rounded,
                                color: AppTheme.accentCyan(context),
                                size: 19,
                              ),
                            ),
                          ),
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
                                  color: AppTheme.accentCyan(context),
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
      color: AppTheme.accentCyan(context),
      backgroundColor: AppTheme.surface(context),
      onRefresh: _loadFiles,
      child: _viewMode == ViewMode.list
          ? ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
              itemCount: displayedFiles.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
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
            )
          : GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.78,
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
            ),
    );
  }
}
