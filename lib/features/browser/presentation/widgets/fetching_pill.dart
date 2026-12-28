import 'package:flutter/material.dart';

import '../../../../core/themes/app_theme.dart';

class FetchingPill extends StatelessWidget {
  const FetchingPill({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
        decoration: BoxDecoration(
          color: AppTheme.surfaceLow(context),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: AppTheme.primary(context), width: 1.2),
          boxShadow: AppTheme.dockShadow(context),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation(AppTheme.primary(context)),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'EXTRACTING STREAMS...',
              style: AppTheme.monoStyle(
                context,
                size: 11.5,
                weight: FontWeight.w600,
                color: AppTheme.onSurface(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
