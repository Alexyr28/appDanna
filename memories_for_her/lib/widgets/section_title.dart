import 'package:flutter/material.dart';
import '../constants.dart';
import '../theme/app_theme.dart';
import 'graffiti_accents.dart';

/// Large section title: icon tile (with spray-paint dust behind it), a big
/// title and an optional secondary subtitle. By default the title uses the
/// graffiti marker face with a brush underline; pass `graffiti: false` or a
/// custom [titleStyle] to opt out (Letter / Women's Day keep their script).
class SectionTitle extends StatelessWidget {
  final String title;
  final IconData? leadingIcon;

  /// Kept for API compatibility; the large-title layout shows one icon only.
  final IconData? trailingIcon;
  final Color iconColor;
  final TextStyle? titleStyle;
  final double titleFontSize;
  final CrossAxisAlignment alignment;
  final bool graffiti;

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
    this.graffiti = true,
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
    final useGraffiti = graffiti && titleStyle == null;
    final narrow = MediaQuery.sizeOf(context).width < 380;
    final resolvedTitleStyle = titleStyle ??
        (useGraffiti
            ? AppTheme.graffitiFont.copyWith(fontSize: narrow ? 30 : 34)
            : AppTheme.headingFont.copyWith(fontSize: titleFontSize));
    final subtitle = subtitleChip ?? subtitleText;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: alignment,
      children: [
        if (leadingIcon != null) ...[
          SizedBox(
            width: 36,
            height: 36,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                if (useGraffiti)
                  const Positioned(
                    left: -27,
                    top: -27,
                    child: SpraySplatter(size: 90),
                  ),
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(leadingIcon, color: iconColor, size: 20),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
        Text(title, textAlign: textAlign, style: resolvedTitleStyle),
        if (useGraffiti) ...[
          const SizedBox(height: 2),
          const BrushUnderline(width: 132),
        ],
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
