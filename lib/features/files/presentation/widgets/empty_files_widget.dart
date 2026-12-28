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
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: GlassCard(
          borderRadius: 18,
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const MunDownLogoMark(size: 42),
                  Text(
                    '0 FILES',
                    style: AppTheme.monoStyle(context, size: 11),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Your Media Vault is empty.',
                style: AppTheme.displayStyle(context, size: 22),
              ),
              const SizedBox(height: 8),
              Text(
                'Downloaded videos and audio tracks are stored locally here with optional Face ID vault protection.',
                style: AppTheme.bodyStyle(
                  context,
                  size: 13.5,
                  color: AppTheme.dimText(context),
                ),
              ),
              if (onBrowseTap != null) ...[
                const SizedBox(height: 22),
                CyberGradientButton(
                  label: 'Browse Media',
                  icon: Icons.explore_outlined,
                  height: 46,
                  borderRadius: 12,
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
