import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../injection_container.dart' as di;
import '../../../browser/presentation/pages/browser_page.dart';
import '../../../downloader/presentation/bloc/downloader_bloc.dart';
import '../../../downloader/presentation/pages/downloader_page.dart';
import '../../../files/presentation/pages/files_page.dart';
import '../../../settings/presentation/pages/settings_page.dart';
import '../widgets/widgets.dart';

/// Root scaffold hosting the real GPU-shader iOS 26 `GlassTabBar.bottom`
/// floating cleanly over full-bleed Apple Music screens (`extendBody: true`).
class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});
  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _currentIndex = 0;
  final _pageController = PageController();
  late final DownloaderBloc _downloaderBloc;

  @override
  void initState() {
    super.initState();
    _downloaderBloc = di.sl<DownloaderBloc>();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _downloaderBloc.close();
    super.dispose();
  }

  void _onTabTapped(int index) {
    setState(() => _currentIndex = index);
    _pageController.jumpToPage(index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: BlocProvider<DownloaderBloc>.value(
        value: _downloaderBloc,
        child: PageView(
          controller: _pageController,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            BrowserPage(onTabSwitch: _onTabTapped),
            DownloaderPage(onBrowseTap: () => _onTabTapped(0)),
            FilesPage(onBrowseTap: () => _onTabTapped(0)),
            SettingsPage(),
          ],
        ),
      ),
      bottomNavigationBar: CyberBottomNav(
        currentIndex: _currentIndex,
        onTabTapped: _onTabTapped,
        downloaderBloc: _downloaderBloc,
        overPlatformView: _currentIndex == 0,
      ),
    );
  }
}
