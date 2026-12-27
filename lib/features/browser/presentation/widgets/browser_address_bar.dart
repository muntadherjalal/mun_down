import 'package:flutter/material.dart';

import '../../../../core/themes/app_theme.dart';

/// Compact Cyber Glass address bar shown while browsing an active webpage.
class BrowserAddressBar extends StatelessWidget {
  final TextEditingController controller;
  final String currentUrl;
  final bool isLoading;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onHome;

  const BrowserAddressBar({
    super.key,
    required this.controller,
    required this.currentUrl,
    required this.isLoading,
    required this.onSubmitted,
    required this.onHome,
  });

  bool get _isSecure => currentUrl.startsWith('https://');

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Row(
        children: [
          Material(
            color: AppTheme.surface(context),
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: onHome,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.glassBorder(context)),
                ),
                child: Icon(
                  Icons.home_rounded,
                  size: 19,
                  color: AppTheme.accentCyan(context),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: AppTheme.surface(context),
                borderRadius: BorderRadius.circular(13),
                border: Border.all(
                  color: isLoading
                      ? AppTheme.accentCyan(context).withAlpha(110)
                      : AppTheme.glassBorder(context),
                ),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 11),
                  Icon(
                    _isSecure
                        ? Icons.lock_rounded
                        : Icons.public_rounded,
                    size: 15,
                    color: _isSecure
                        ? AppTheme.kSuccessGreen
                        : AppTheme.dimText(context),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: controller,
                      style: TextStyle(
                        color: AppTheme.onSurface(context),
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                      ),
                      decoration: InputDecoration(
                        isDense: true,
                        filled: false,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        hintText: 'Search or enter URL...',
                        hintStyle: TextStyle(
                          color: AppTheme.dimText(context),
                          fontSize: 13.5,
                        ),
                        contentPadding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                      textInputAction: TextInputAction.go,
                      onSubmitted: onSubmitted,
                    ),
                  ),
                  if (controller.text.isNotEmpty)
                    IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 34,
                        minHeight: 34,
                      ),
                      icon: Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: AppTheme.dimText(context),
                      ),
                      onPressed: controller.clear,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
