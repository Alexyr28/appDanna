import 'package:flutter/material.dart';
import '../constants.dart';
import '../theme/app_theme.dart';

/// iOS-style large title: small colored eyebrow (icon + caption), a big
/// bold title, and an optional secondary subtitle line.
class SectionTitle extends StatelessWidget {
  final String title;
  final IconData? leadingIcon;

  /// Kept for API compatibility; the large-title layout shows one icon only.
  final IconData? trailingIcon;
  final Color iconColor;
  final TextStyle? titleStyle;
  final double titleFontSize;
  final CrossAxisAlignment alignment;

  /// Short secondary line under the title (formerly rendered as a chip).
  final String? subtitleChip;
  final Color? chipBackground;
  final Color? chipTextColor;
  final TextStyle? subtitleChipStyle;

  /// Subtitle rendered as plain text (Women's Day banner).
  final String? subtitleText;
  final Color? subtitleTextColor;

  const SectionTitle({
    super.key,
    required this.title,
    this.leadingIcon,
    this.trailingIcon,
    this.iconColor = AppColors.accentBlue,
    this.titleStyle,
    this.titleFontSize = 34,
    this.alignment = CrossAxisAlignment.start,
    this.subtitleChip,
    this.chipBackground,
    this.chipTextColor,
    this.subtitleChipStyle,
    this.subtitleText,
    this.subtitleTextColor,
  });

  @override
  Widget build(BuildContext context) {
    final centered = alignment == CrossAxisAlignment.center;
    final textAlign = centered ? TextAlign.center : TextAlign.start;
    final resolvedTitleStyle =
        titleStyle ?? AppTheme.headingFont.copyWith(fontSize: titleFontSize);
    final subtitle = subtitleChip ?? subtitleText;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: alignment,
      children: [
        if (leadingIcon != null) ...[
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(leadingIcon, color: iconColor, size: 20),
          ),
          const SizedBox(height: 14),
        ],
        Text(title, textAlign: textAlign, style: resolvedTitleStyle),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: textAlign,
            style: subtitleChipStyle ??
                AppTheme.body.copyWith(
                  fontSize: 17,
                  color: subtitleTextColor ??
                      chipTextColor ??
                      AppColors.secondaryText,
                ),
          ),
        ],
      ],
    );
  }
}
