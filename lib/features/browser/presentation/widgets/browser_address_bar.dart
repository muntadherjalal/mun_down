import 'package:flutter/material.dart';

import '../../../../core/themes/app_theme.dart';

/// Tactile pill address bar shown when browsing a live site.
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
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: Row(
        children: [
          Material(
            color: AppTheme.surfaceLow(context),
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: onHome,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.hairline(context)),
                ),
                child: Icon(
                  Icons.home_outlined,
                  size: 19,
                  color: AppTheme.onSurface(context),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: AppTheme.surfaceLow(context),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: isLoading
                      ? AppTheme.primary(context)
                      : AppTheme.hairline(context),
                ),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  Icon(
                    _isSecure ? Icons.lock_rounded : Icons.public_rounded,
                    size: 14,
                    color: _isSecure
                        ? AppTheme.success(context)
                        : AppTheme.dimText(context),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: controller,
                      style: AppTheme.monoStyle(
                        context,
                        size: 12.5,
                        color: AppTheme.onSurface(context),
                        letterSpacing: 0,
                      ),
                      decoration: InputDecoration(
                        isDense: true,
                        filled: false,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        hintText: 'Paste URL or search web...',
                        hintStyle: AppTheme.bodyStyle(
                          context,
                          size: 13.5,
                          color: AppTheme.dimText(context),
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
