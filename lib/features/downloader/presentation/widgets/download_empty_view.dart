import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/themes/app_theme.dart';
import '../../../../core/widgets/widgets.dart';

/// Lush Apple Music × iOS 26 Liquid Glass empty state for Downloads.
class DownloadEmptyView extends StatelessWidget {
  final VoidCallback? onBrowseTap;
  final ValueChanged<String> onPasteUrl;

  const DownloadEmptyView({
    super.key,
    this.onBrowseTap,
    required this.onPasteUrl,
  });

  Future<void> _handlePaste(BuildContext context) async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final url = data?.text?.trim();
    if (url != null &&
        (url.startsWith('http://') || url.startsWith('https://'))) {
      onPasteUrl(url);
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Copy a video or audio link first',
            style: AppTheme.bodyStyle(
              context,
              size: 13.5,
              color: Colors.white,
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDark(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 118),
      child: GlassCard(
        borderRadius: 28,
        accentColor: AppTheme.roseCrimson,
        borderAlpha: dark ? 0.24 : 0.14,
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const MunDownLogoMark(size: 68),
            const SizedBox(height: 20),
            Text(
              'No Active Downloads',
              textAlign: TextAlign.center,
              style: AppTheme.displayStyle(context, size: 22),
            ),
            const SizedBox(height: 8),
            Text(
              'Paste a video or audio link from your clipboard, or open the Browser to download in full HD.',
              textAlign: TextAlign.center,
              style: AppTheme.bodyStyle(
                context,
                size: 14,
                color: AppTheme.dimText(context),
              ),
            ),
            const SizedBox(height: 24),
            CyberGradientButton(
              label: 'Paste & Download',
              icon: Icons.content_paste_go_rounded,
              height: 50,
              borderRadius: 999,
              onPressed: () => _handlePaste(context),
            ),
            if (onBrowseTap != null) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: onBrowseTap,
                  icon: Icon(
                    Icons.explore_rounded,
                    size: 19,
                    color: AppTheme.onSurface(context),
                  ),
                  label: Text(
                    'Open Browser',
                    style: AppTheme.titleStyle(context, size: 14.5),
                  ),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: dark
                        ? Colors.white.withAlpha(18)
                        : Colors.black.withAlpha(10),
                    side: BorderSide(
                      color: dark
                          ? Colors.white.withAlpha(36)
                          : Colors.black.withAlpha(16),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
