import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../../core/themes/app_theme.dart';

class FetchingPill extends StatelessWidget {
  const FetchingPill({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: AppTheme.glass(context),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: AppTheme.accentCyan(context).withAlpha(100),
                width: 1.2,
              ),
              boxShadow: AppTheme.cardShadow(
                context,
                accentGlow: AppTheme.neonCyan,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    valueColor: AlwaysStoppedAnimation(
                      AppTheme.accentCyan(context),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Fetching qualities...',
                  style: TextStyle(
                    color: AppTheme.onSurface(context),
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
