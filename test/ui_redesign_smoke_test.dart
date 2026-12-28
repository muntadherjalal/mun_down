import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mun_down/core/themes/app_theme.dart';
import 'package:mun_down/core/widgets/widgets.dart';
import 'package:mun_down/features/browser/presentation/widgets/widgets.dart';
import 'package:mun_down/features/downloader/domain/entities/download_entity.dart';
import 'package:mun_down/features/downloader/presentation/widgets/widgets.dart';
import 'package:mun_down/features/files/presentation/pages/files_page.dart';
import 'package:mun_down/features/files/presentation/widgets/widgets.dart';
import 'package:mun_down/features/settings/presentation/widgets/widgets.dart';

void main() {
  Widget wrapTheme(Widget child, {required ThemeData theme}) {
    return MaterialApp(
      theme: theme,
      home: Scaffold(body: child),
    );
  }

  testWidgets(
    'Apple Music x iOS 26 Liquid Glass UI renders cleanly in Dark & Light mode',
    (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      for (final theme in [AppTheme.darkTheme, AppTheme.lightTheme]) {
        final urlController = TextEditingController();
        await tester.pumpWidget(
          wrapTheme(
            BrowserStartPage(
              urlBarController: urlController,
              onNavigate: (_) {},
            ),
            theme: theme,
          ),
        );
        expect(find.text('YouTube'), findsOneWidget);
        expect(find.text('Paste'), findsOneWidget);

        await tester.pumpWidget(
          wrapTheme(
            BrowserBottomBar(
              isStartPage: false,
              isLoading: false,
              isFetchingStreams: false,
              onBack: () {},
              onForward: () {},
              onHome: () {},
              onReload: () {},
              onHistory: () {},
              onBookmarks: () {},
              onDownloadPressed: () {},
            ),
            theme: theme,
          ),
        );
        expect(find.text('Download Media'), findsOneWidget);

        await tester.pumpWidget(
          wrapTheme(
            DownloadActiveCard(
              entity: const DownloadEntity(
                id: '1',
                originalUrl: 'https://youtube.com/watch?v=123',
                title: 'Midnight Sessions',
                progress: 0.68,
                savePath: '/tmp/video.mp4',
                status: DownloadStatus.downloading,
                totalBytes: 48 * 1024 * 1024,
                receivedBytes: 32400 * 1024,
              ),
              isPaused: false,
              onPrimaryAction: () {},
              onCancel: () {},
            ),
            theme: theme,
          ),
        );
        expect(find.text('68%'), findsOneWidget);
        expect(find.text('Pause'), findsOneWidget);

        await tester.pumpWidget(
          wrapTheme(
            FilesControlBar(
              currentFilter: LibraryFilter.all,
              onFilterChanged: (_) {},
              viewMode: ViewMode.grid,
              onViewModeChanged: (_) {},
            ),
            theme: theme,
          ),
        );
        expect(find.text('All'), findsOneWidget);

        ThemeMode selectedMode = ThemeMode.dark;
        await tester.pumpWidget(
          wrapTheme(
            Padding(
              padding: const EdgeInsets.all(20),
              child: ThemeModePicker(
                currentMode: selectedMode,
                onChanged: (m) => selectedMode = m,
              ),
            ),
            theme: theme,
          ),
        );
        await tester.tap(find.text('Light'));
        await tester.pump();
        expect(selectedMode, ThemeMode.light);

        await tester.pumpWidget(
          wrapTheme(EmptyFilesWidget(onBrowseTap: () {}), theme: theme),
        );
        expect(find.text('Your Library is Empty'), findsOneWidget);

        await tester.pumpWidget(
          wrapTheme(const Center(child: MunDownLogoMark(size: 56)), theme: theme),
        );

        urlController.dispose();
      }
    },
  );
}
