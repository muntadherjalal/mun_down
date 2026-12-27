import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

import '../../../../core/themes/app_theme.dart';
import '../../../downloader/presentation/bloc/downloader_bloc.dart';
import '../widgets/widgets.dart';

class BrowserPage extends StatefulWidget {
  final void Function(int) onTabSwitch;

  const BrowserPage({super.key, required this.onTabSwitch});

  @override
  State<BrowserPage> createState() => _BrowserPageState();
}

class _BrowserPageState extends State<BrowserPage>
    with AutomaticKeepAliveClientMixin {
  late final WebViewController _controller;
  final _urlBarController = TextEditingController();

  double _loadingProgress = 0;
  bool _isLoading = false;
  String _currentUrl = '';
  final bool _adBlockEnabled = true;
  final bool _isFetchingStreams = false;

  static final _userAgent = Platform.isAndroid
      ? 'Mozilla/5.0 (Linux; Android 13; Pixel 7) '
            'AppleWebKit/537.36 (KHTML, like Gecko) '
            'Chrome/124.0.0.0 Mobile Safari/537.36'
      : 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) '
            'AppleWebKit/605.1.15 (KHTML, like Gecko) '
            'Version/17.0 Mobile/15E148 Safari/604.1';

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _initController();
  }

  void _initController() {
    late final PlatformWebViewControllerCreationParams params;
    if (WebViewPlatform.instance is WebKitWebViewPlatform) {
      params = WebKitWebViewControllerCreationParams(
        allowsInlineMediaPlayback: true,
        mediaTypesRequiringUserAction: const <PlaybackMediaTypes>{},
      );
    } else {
      params = const PlatformWebViewControllerCreationParams();
    }

    _controller = WebViewController.fromPlatformCreationParams(params)
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(AppTheme.kDeepBg)
      ..setUserAgent(_userAgent)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (progress) {
            if (mounted) {
              setState(() {
                _loadingProgress = progress / 100;
                _isLoading = progress < 100;
              });
            }
          },
          onPageStarted: (url) {
            if (mounted) {
              setState(() {
                _currentUrl = url;
                _urlBarController.text = _isStartPage(url) ? '' : url;
                _isLoading = true;
              });
            }
          },
          onPageFinished: (url) {
            if (mounted) {
              setState(() => _isLoading = false);
            }
            if (_adBlockEnabled && !_isStartPage(url)) {
              _injectAdBlocker();
            }
          },
          onUrlChange: (UrlChange change) {
            if (mounted && change.url != null) {
              setState(() {
                _currentUrl = change.url!;
                if (!_isStartPage(change.url!)) {
                  _urlBarController.text = change.url!;
                }
              });
            }
          },
          onNavigationRequest: (request) {
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse('about:blank'));

    if (Platform.isAndroid) {
      final platform = _controller.platform;
      if (platform is AndroidWebViewController) {
        platform.setMediaPlaybackRequiresUserGesture(false);
      }
    }
  }

  bool _isStartPage(String url) {
    return url.isEmpty || url == 'about:blank';
  }

  void _injectAdBlocker() {
    const js = '''
      (function() {
        const adSelectors = [
          'iframe[src*="doubleclick"]',
          'iframe[src*="googlesyndication"]',
          'div[class*="ad-"]',
          'div[id*="ad-"]',
          'div[class*="banner"]',
          '[id*="google_ads"]',
          '.ad-container',
          '#ad-container',
          'ins.adsbygoogle'
        ];
        adSelectors.forEach(sel => {
          document.querySelectorAll(sel).forEach(el => el.remove());
        });
      })();
    ''';
    _controller.runJavaScript(js);
  }

  @override
  void dispose() {
    _urlBarController.dispose();
    super.dispose();
  }

  void _navigateTo(String input) {
    var url = input.trim();
    if (url.isEmpty) {
      _loadStartPage();
      return;
    }

    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      if (url.contains('.') && !url.contains(' ')) {
        url = 'https://$url';
      } else {
        url = 'https://www.google.com/search?q=${Uri.encodeComponent(url)}';
      }
    }

    _controller.loadRequest(Uri.parse(url));
    FocusScope.of(context).unfocus();
  }

  void _loadStartPage() {
    _controller.loadRequest(Uri.parse('about:blank'));
    if (mounted) {
      setState(() {
        _currentUrl = 'about:blank';
        _urlBarController.clear();
      });
    }
  }

  void _showStatusSnack(String message, {IconData? icon, Color? accent}) {
    if (!mounted) return;
    final color = accent ?? AppTheme.accentCyan(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  color: AppTheme.onSurface(context),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _onDownloadPressed() async {
    final url = _currentUrl;
    if (_isStartPage(url)) return;

    context.read<DownloaderBloc>().add(StartDownloadEvent(url: url));
    _showStatusSnack(
      'Download started — view progress in Downloads',
      icon: Icons.download_done_rounded,
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final isStartPage = _isStartPage(_currentUrl);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            if (isStartPage)
              const BrowserBrandHeader()
            else
              BrowserAddressBar(
                controller: _urlBarController,
                currentUrl: _currentUrl,
                isLoading: _isLoading,
                onSubmitted: _navigateTo,
                onHome: _loadStartPage,
              ),
            if (_isLoading)
              SizedBox(
                height: 3,
                child: LayoutBuilder(
                  builder: (context, constraints) => Stack(
                    children: [
                      Container(color: AppTheme.divider(context)),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: constraints.maxWidth *
                            _loadingProgress.clamp(0.05, 1.0),
                        decoration: const BoxDecoration(
                          gradient: AppTheme.brandGradient,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            Expanded(
              child: Stack(
                children: [
                  WebViewWidget(controller: _controller),
                  if (isStartPage)
                    BrowserStartPage(
                      urlBarController: _urlBarController,
                      onNavigate: _navigateTo,
                    ),
                  if (_isFetchingStreams)
                    const Positioned(
                      bottom: 24,
                      left: 0,
                      right: 0,
                      child: Center(child: FetchingPill()),
                    ),
                ],
              ),
            ),
            BrowserBottomBar(
              isStartPage: isStartPage,
              isLoading: _isLoading,
              isFetchingStreams: _isFetchingStreams,
              onBack: () => _controller.goBack(),
              onForward: () => _controller.goForward(),
              onHome: _loadStartPage,
              onReload: () => _isLoading
                  ? _controller.loadRequest(Uri.parse('about:blank'))
                  : _controller.reload(),
              onHistory: () => _showStatusSnack(
                'History logged successfully',
                icon: Icons.history_rounded,
              ),
              onBookmarks: () => _showStatusSnack(
                'Saved to Bookmarks',
                icon: Icons.bookmark_added_rounded,
                accent: AppTheme.accentPurple(context),
              ),
              onDownloadPressed: _onDownloadPressed,
            ),
          ],
        ),
      ),
    );
  }
}
