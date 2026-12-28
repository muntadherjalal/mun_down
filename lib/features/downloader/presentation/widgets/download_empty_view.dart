import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/themes/app_theme.dart';
import '../../../../core/widgets/widgets.dart';

/// Clean architectural empty state for Downloads Studio with quick clipboard
/// capture and Browser jump controls.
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
            'Copy a valid video or media URL first',
            style: AppTheme.bodyStyle(
              context,
              size: 13,
              color: AppTheme.isDark(context)
                  ? AppTheme.darkOnSurface
                  : Colors.white,
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GlassCard(
            borderRadius: 18,
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const MunDownLogoMark(size: 44),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.surface(context),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppTheme.hairline(context)),
                      ),
                      child: Text(
                        'STANDBY',
                        style: AppTheme.monoStyle(
                          context,
                          size: 10.5,
                          weight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Text(
                  'Ready to capture.',
                  style: AppTheme.displayStyle(context, size: 24),
                ),
                const SizedBox(height: 8),
                Text(
                  'Paste a direct media URL from your clipboard or launch the stream browser to extract video & audio.',
                  style: AppTheme.bodyStyle(
                    context,
                    size: 13.5,
                    color: AppTheme.dimText(context),
                  ),
                ),
                const SizedBox(height: 24),
                CyberGradientButton(
                  label: 'Paste & Download',
                  icon: Icons.content_paste_go_rounded,
                  height: 46,
                  borderRadius: 12,
                  onPressed: () => _handlePaste(context),
                ),
                if (onBrowseTap != null) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: OutlinedButton.icon(
                      onPressed: onBrowseTap,
                      icon: Icon(
                        Icons.explore_outlined,
                        size: 18,
                        color: AppTheme.onSurface(context),
                      ),
                      label: Text(
                        'Open Browser',
                        style: AppTheme.titleStyle(context, size: 14),
                      ),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: AppTheme.surface(context),
                        side: BorderSide(color: AppTheme.hairline(context)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
