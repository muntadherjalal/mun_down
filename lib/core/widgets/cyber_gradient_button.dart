import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../themes/app_theme.dart';

/// Tactile industrial primary CTA button in Electric Vermilion (`#FF4D26`)
/// with crisp 100ms damped press feedback per MunDown Studio `DESIGN.md`.
class CyberGradientButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final double height;
  final double borderRadius;
  final bool loading;
  final List<Color>? colors;

  const CyberGradientButton({
    super.key,
    required this.label,
    this.icon,
    required this.onPressed,
    this.height = 48,
    this.borderRadius = 12,
    this.loading = false,
    this.colors,
  });

  @override
  State<CyberGradientButton> createState() => _CyberGradientButtonState();
}

class _CyberGradientButtonState extends State<CyberGradientButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null && !widget.loading;
    final bgColor = enabled
        ? (widget.colors != null && widget.colors!.isNotEmpty
            ? widget.colors!.first
            : AppTheme.primary(context))
        : AppTheme.surfaceHigh(context);
    final fgColor = enabled
        ? (widget.colors != null && widget.colors!.isNotEmpty
            ? AppTheme.kOnGradient
            : AppTheme.onPrimary(context))
        : AppTheme.disabled(context);

    return AnimatedScale(
      scale: _pressed && enabled ? 0.98 : 1.0,
      duration: const Duration(milliseconds: 100),
      curve: Curves.easeOut,
      child: GestureDetector(
        onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
        onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
        onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          width: double.infinity,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            color: bgColor,
            border: enabled
                ? null
                : Border.all(color: AppTheme.hairline(context), width: 1),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              onTap: enabled
                  ? () {
                      HapticFeedback.lightImpact();
                      widget.onPressed?.call();
                    }
                  : null,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.loading) ...[
                        SizedBox(
                          width: 17,
                          height: 17,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            valueColor: AlwaysStoppedAnimation<Color>(fgColor),
                          ),
                        ),
                        const SizedBox(width: 10),
                      ] else if (widget.icon != null) ...[
                        Icon(widget.icon, size: 19, color: fgColor),
                        const SizedBox(width: 8),
                      ],
                      Flexible(
                        child: Text(
                          widget.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.titleStyle(
                            context,
                            size: 14.5,
                            weight: FontWeight.w700,
                            color: fgColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
