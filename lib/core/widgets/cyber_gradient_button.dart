import 'package:flutter/material.dart';

import '../themes/app_theme.dart';

/// High-contrast neon gradient CTA button with glow and press-scale feedback.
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
    this.height = 50,
    this.borderRadius = 16,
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
    final gradientColors =
        widget.colors ?? const [AppTheme.neonPurple, AppTheme.neonCyan];

    return AnimatedScale(
      scale: _pressed && enabled ? 0.975 : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOut,
      child: GestureDetector(
        onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
        onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
        onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: double.infinity,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            gradient: enabled
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: gradientColors,
                  )
                : null,
            color: enabled ? null : AppTheme.glassTint(context),
            border: Border.all(
              color: enabled
                  ? AppTheme.kOnGradient.withAlpha(45)
                  : AppTheme.glassBorder(context),
              width: 1,
            ),
            boxShadow: enabled
                ? AppTheme.neonGlow(gradientColors.last, intensity: 0.95)
                : null,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              onTap: enabled ? widget.onPressed : null,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.loading) ...[
                        SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              enabled
                                  ? AppTheme.kOnGradient
                                  : AppTheme.disabled(context),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                      ] else if (widget.icon != null) ...[
                        Icon(
                          widget.icon,
                          size: 20,
                          color: enabled
                              ? AppTheme.kOnGradient
                              : AppTheme.disabled(context),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Flexible(
                        child: Text(
                          widget.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.3,
                            color: enabled
                                ? AppTheme.kOnGradient
                                : AppTheme.disabled(context),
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
