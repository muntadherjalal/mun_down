import 'package:flutter/material.dart';

class MetaChip extends StatelessWidget {
  final String text;
  final Color color;
  final bool outlined;
  final IconData? icon;

  const MetaChip({
    super.key,
    required this.text,
    required this.color,
    this.outlined = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
      decoration: BoxDecoration(
        color: outlined ? color.withAlpha(10) : color.withAlpha(24),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: color.withAlpha(outlined ? 95 : 40),
          width: 0.9,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 10, color: color),
            const SizedBox(width: 3),
          ],
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}
