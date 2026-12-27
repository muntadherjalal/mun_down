import 'package:flutter/material.dart';

import '../../../../core/themes/app_theme.dart';
import '../../../../core/widgets/cyber_gradient_button.dart';

class EmptyFilesWidget extends StatelessWidget {
  final VoidCallback? onBrowseTap;

  const EmptyFilesWidget({super.key, this.onBrowseTap});

  @override
  Widget build(BuildContext context) {
    final cyan = AppTheme.accentCyan(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppTheme.neonPurple.withAlpha(42),
                    AppTheme.neonCyan.withAlpha(30),
                  ],
                ),
                border: Border.all(
                  color: cyan.withAlpha(85),
                  width: 1.2,
                ),
                boxShadow: AppTheme.neonGlow(AppTheme.neonCyan, intensity: 0.4),
              ),
              child: Icon(
                Icons.video_library_rounded,
                size: 38,
                color: cyan,
              ),
            ),
            const SizedBox(height: 22),
            Text(
              'Your Library is Empty',
              style: TextStyle(
                color: AppTheme.onSurface(context),
                fontSize: 19,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.2,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Downloaded videos and audio tracks will be organized right here for offline playback.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppTheme.dimText(context),
                fontSize: 13.5,
                height: 1.45,
              ),
            ),
            if (onBrowseTap != null) ...[
              const SizedBox(height: 24),
              SizedBox(
                width: 230,
                child: CyberGradientButton(
                  label: 'Browse Media',
                  icon: Icons.language_rounded,
                  height: 46,
                  borderRadius: 14,
                  onPressed: onBrowseTap,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
