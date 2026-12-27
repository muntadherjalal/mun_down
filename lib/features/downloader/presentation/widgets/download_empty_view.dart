import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/themes/app_theme.dart';
import '../../../../core/widgets/widgets.dart';

/// Cyber Glass empty state for the Downloads tab with animated pulsing orb
/// and quick actions to paste a URL or open the Browser tab.
class DownloadEmptyView extends StatefulWidget {
  final VoidCallback? onBrowseTap;
  final ValueChanged<String> onPasteUrl;

  const DownloadEmptyView({
    super.key,
    this.onBrowseTap,
    required this.onPasteUrl,
  });

  @override
  State<DownloadEmptyView> createState() => _DownloadEmptyViewState();
}

class _DownloadEmptyViewState extends State<DownloadEmptyView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _handlePaste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final url = data?.text?.trim();
    if (url != null &&
        (url.startsWith('http://') || url.startsWith('https://'))) {
      widget.onPasteUrl(url);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Copy a valid video or media link first',
            style: TextStyle(color: AppTheme.onSurface(context), fontSize: 13),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            NeonPulseOrb(
              animation: _pulseController,
              size: 82,
              icon: Icons.download_rounded,
            ),
            const SizedBox(height: 22),
            Text(
              'No Active Downloads',
              style: TextStyle(
                color: AppTheme.onSurface(context),
                fontSize: 20,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Browse any site and tap Download, or paste a direct media URL from your clipboard.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppTheme.dimText(context),
                fontSize: 13.5,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 26),
            SizedBox(
              width: 240,
              child: CyberGradientButton(
                label: 'Paste & Download',
                icon: Icons.content_paste_go_rounded,
                height: 48,
                borderRadius: 15,
                onPressed: _handlePaste,
              ),
            ),
            if (widget.onBrowseTap != null) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: 240,
                child: OutlinedButton.icon(
                  onPressed: widget.onBrowseTap,
                  icon: Icon(
                    Icons.language_rounded,
                    size: 18,
                    color: AppTheme.accentCyan(context),
                  ),
                  label: Text(
                    'Open Browser',
                    style: TextStyle(
                      color: AppTheme.onSurface(context),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    side: BorderSide(color: AppTheme.glassBorder(context)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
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
