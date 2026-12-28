import 'package:flutter/material.dart';

import '../../../../core/themes/app_theme.dart';
import '../../../../core/widgets/widgets.dart';

class EmptyFilesWidget extends StatelessWidget {
  final VoidCallback? onBrowseTap;

  const EmptyFilesWidget({super.key, this.onBrowseTap});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 118),
        child: GlassCard(
          borderRadius: 28,
          accentColor: AppTheme.roseCrimson,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const MunDownLogoMark(size: 64),
              const SizedBox(height: 18),
              Text(
                'Your Library is Empty',
                textAlign: TextAlign.center,
                style: AppTheme.displayStyle(context, size: 22),
              ),
              const SizedBox(height: 8),
              Text(
                'Downloaded videos and audio tracks appear here with offline playback and Face ID Vault.',
                textAlign: TextAlign.center,
                style: AppTheme.bodyStyle(
                  context,
                  size: 14,
                  color: AppTheme.dimText(context),
                ),
              ),
              if (onBrowseTap != null) ...[
                const SizedBox(height: 22),
                CyberGradientButton(
                  label: 'Browse Media',
                  icon: Icons.explore_rounded,
                  height: 50,
                  borderRadius: 999,
                  onPressed: onBrowseTap,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
