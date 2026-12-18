import 'package:flutter/material.dart';

/// Header shell used across screens. By default it is an iOS-style
/// "large title" area: no box, just generous spacing around [child].
/// Pass [gradientColors] (e.g. Women's Day) to render it as a soft
/// rounded banner instead.
class DecorativeHeader extends StatelessWidget {
  final Widget child;
  final List<Color>? gradientColors;
  final Color? borderColor;
  final Color? shadowColor;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;

  const DecorativeHeader({
    super.key,
    required this.child,
    this.gradientColors,
    this.borderColor,
    this.shadowColor,
    this.borderRadius = 24,
    this.padding,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    final colors = gradientColors;
    if (colors == null) {
      return Padding(
        padding: margin ?? EdgeInsets.zero,
        child: Padding(
          padding: padding ?? const EdgeInsets.only(top: 12, bottom: 8),
          child: child,
        ),
      );
    }

    return Container(
      margin: margin,
      padding: padding ?? const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
        borderRadius: BorderRadius.circular(borderRadius),
        border: borderColor != null
            ? Border.all(color: borderColor!, width: 1)
            : null,
        boxShadow: [
          if (shadowColor != null)
            BoxShadow(
              color: shadowColor!,
              blurRadius: 30,
              offset: const Offset(0, 12),
            ),
        ],
      ),
      child: child,
    );
  }
}
