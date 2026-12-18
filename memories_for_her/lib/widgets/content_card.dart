import 'package:flutter/material.dart';
import '../constants.dart';
import '../theme/app_spacing.dart';

/// Reusable rounded card used for message bodies, timeline tiles, playlist
/// rows, etc. iOS-style: white surface, no border by default, and a soft
/// two-layer shadow instead of a heavy one.
class ContentCard extends StatelessWidget {
  final Widget child;
  final Color background;
  final Gradient? gradient;
  final Color? borderColor;
  final double borderWidth;
  final Color? shadowColor;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;

  const ContentCard({
    super.key,
    required this.child,
    this.background = AppColors.surface,
    this.gradient,
    this.borderColor,
    this.borderWidth = 1,
    this.shadowColor,
    this.borderRadius = AppSpacing.cardRadius,
    this.padding = const EdgeInsets.all(20),
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    final shadow = shadowColor ?? const Color(0xFF1D1D1F);
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: gradient == null ? background : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(borderRadius),
        border: borderColor != null
            ? Border.all(color: borderColor!, width: borderWidth)
            : null,
        boxShadow: [
          BoxShadow(
            color: shadow.withValues(alpha: 0.04),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
          BoxShadow(
            color: shadow.withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}
