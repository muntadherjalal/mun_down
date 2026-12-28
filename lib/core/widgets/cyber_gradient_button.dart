import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../themes/app_theme.dart';

/// Tactile Apple Music × iOS 26 Liquid Glass primary pill button with
/// luminous Rose-Crimson fill, specular top highlight, and spring press scale.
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
    this.borderRadius = 999,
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
    final gradientColors = widget.colors ??
        [AppTheme.primary(context), AppTheme.roseCrimsonBright];

    return AnimatedScale(
      scale: _pressed && enabled ? 0.965 : 1.0,
      duration: const Duration(milliseconds: 140),
      curve: const Cubic(0.2, 0.8, 0.2, 1),
      child: GestureDetector(
        onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
        onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
        onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: double.infinity,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            gradient: enabled
                ? LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: gradientColors,
                  )
                : null,
            color: enabled ? null : AppTheme.glassTint(context),
            border: Border.all(
              color: enabled
                  ? Colors.white.withAlpha(65)
                  : AppTheme.hairline(context),
              width: 1,
            ),
            boxShadow: enabled
                ? AppTheme.neonGlow(gradientColors.first, intensity: 0.85)
                : null,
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
                  padding: const EdgeInsets.symmetric(horizontal: 16),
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
                                  ? Colors.white
                                  : AppTheme.disabled(context),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                      ] else if (widget.icon != null) ...[
                        Icon(
                          widget.icon,
                          size: 19,
                          color: enabled
                              ? Colors.white
                              : AppTheme.disabled(context),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Flexible(
                        child: Text(
                          widget.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.titleStyle(
                            context,
                            size: 15,
                            weight: FontWeight.w600,
                            color: enabled
                                ? Colors.white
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
