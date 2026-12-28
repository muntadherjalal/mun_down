import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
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
    return LiquidGlassWidgets.wrap(
      adaptiveQuality: false,
      brightnessResolver: Theme.maybeBrightnessOf,
      child: MaterialApp(
        theme: theme,
        home: Scaffold(body: child),
      ),
    );
  }

  testWidgets(
    'Apple Music x iOS 26 GPU Liquid Glass UI renders cleanly in Dark & Light mode',
    (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      for (final theme in [AppTheme.darkTheme, AppTheme.lightTheme]) {
        final urlController = TextEditingController();
        await tester.pumpWidget(
          wrapTheme(
            AmbientBackground(
              child: Column(
                children: [
                  const BrowserBrandHeader(),
                  Expanded(
                    child: BrowserStartPage(
                      urlBarController: urlController,
                      onNavigate: (_) {},
                    ),
                  ),
                ],
              ),
            ),
            theme: theme,
          ),
        );
        await tester.pump(const Duration(milliseconds: 450));
        expect(find.text('Browser'), findsOneWidget);
        expect(find.text('YouTube'), findsOneWidget);
        expect(find.text('Paste'), findsOneWidget);

        await tester.pumpWidget(
          wrapTheme(
            BrowserAddressBar(
              controller: urlController,
              currentUrl: 'https://youtube.com',
              isLoading: false,
              onSubmitted: (_) {},
              onHome: () {},
            ),
            theme: theme,
          ),
        );
        await tester.pump(const Duration(milliseconds: 50));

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
        await tester.pump(const Duration(milliseconds: 50));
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
        await tester.pump(const Duration(milliseconds: 400));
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
        await tester.pump(const Duration(milliseconds: 50));
        expect(find.text('All'), findsOneWidget);

        ThemeMode selectedMode = ThemeMode.dark;
        await tester.pumpWidget(
          wrapTheme(
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  ThemeModePicker(
                    currentMode: selectedMode,
                    onChanged: (m) => selectedMode = m,
                  ),
                  const SizedBox(height: 16),
                  SettingsGroupCard(
                    children: [
                      SettingsSwitchRow(
                        icon: CupertinoIcons.doc_on_clipboard,
                        title: 'Auto-paste URL',
                        subtitle: 'From clipboard on startup',
                        value: true,
                        onChanged: (_) {},
                      ),
                    ],
                  ),
                ],
              ),
            ),
            theme: theme,
          ),
        );
        await tester.pump(const Duration(milliseconds: 50));
        await tester.tap(find.text('Light'));
        await tester.pump();
        expect(selectedMode, ThemeMode.light);

        await tester.pumpWidget(
          wrapTheme(
            Scaffold(
              body: const SizedBox.expand(),
              bottomNavigationBar: GlassTabBar.bottom(
                selectedIndex: 1,
                onTabSelected: (_) {},
                quality: GlassQuality.premium,
                maskingQuality: MaskingQuality.high,
                barHeight: 64,
                horizontalPadding: 18,
                verticalPadding: 14,
                tabs: const [
                  GlassTab(
                    icon: Icon(CupertinoIcons.compass),
                    activeIcon: Icon(CupertinoIcons.compass_fill),
                    label: 'Browser',
                  ),
                  GlassTab(
                    icon: Icon(CupertinoIcons.arrow_down_circle),
                    activeIcon: Icon(CupertinoIcons.arrow_down_circle_fill),
                    label: 'Downloads',
                  ),
                  GlassTab(
                    icon: Icon(CupertinoIcons.rectangle_stack),
                    activeIcon: Icon(CupertinoIcons.rectangle_stack_fill),
                    label: 'Library',
                  ),
                  GlassTab(
                    icon: Icon(CupertinoIcons.gear_alt),
                    activeIcon: Icon(CupertinoIcons.gear_alt_fill),
                    label: 'Settings',
                  ),
                ],
              ),
            ),
            theme: theme,
          ),
        );
        await tester.pump(const Duration(milliseconds: 50));
        expect(find.text('Browser'), findsAtLeastNWidgets(1));
        expect(find.text('Downloads'), findsAtLeastNWidgets(1));
        expect(find.text('Library'), findsAtLeastNWidgets(1));
        expect(find.text('Settings'), findsAtLeastNWidgets(1));

        await tester.pumpWidget(
          wrapTheme(EmptyFilesWidget(onBrowseTap: () {}), theme: theme),
        );
        await tester.pump(const Duration(milliseconds: 50));
        expect(find.text('Your Library is Empty'), findsOneWidget);

        await tester.pumpWidget(
          wrapTheme(const Center(child: MunDownLogoMark(size: 56)), theme: theme),
        );
        await tester.pump(const Duration(milliseconds: 50));

        urlController.dispose();
      }
    },
  );
}
