import 'package:flutter/material.dart';
import '../constants.dart';

/// Hairline – heart – hairline accent row.
class DecorativeAccentRow extends StatelessWidget {
  final IconData? icon;
  final double lineWidth;
  final Color color;

  const DecorativeAccentRow({
    super.key,
    this.icon,
    this.lineWidth = 48,
    this.color = AppColors.brightBlue,
  });

  Widget _line() => Container(
        width: lineWidth,
        height: 1,
        color: AppColors.separator,
      );

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _line(),
        if (icon != null) ...[
          const SizedBox(width: 12),
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 12),
          _line(),
        ],
      ],
    );
  }
}

/// Small heart flanked by hairlines, used at the top/bottom of the Letter.
class HeartDivider extends StatelessWidget {
  final Color color;

  const HeartDivider({super.key, this.color = AppColors.brightBlue});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(child: Container(height: 1, color: AppColors.separator)),
        const SizedBox(width: 12),
        Icon(Icons.favorite, color: color.withValues(alpha: 0.45), size: 12),
        const SizedBox(width: 6),
        Icon(Icons.favorite, color: color, size: 16),
        const SizedBox(width: 6),
        Icon(Icons.favorite, color: color.withValues(alpha: 0.45), size: 12),
        const SizedBox(width: 12),
        Expanded(child: Container(height: 1, color: AppColors.separator)),
      ],
    );
  }
}
