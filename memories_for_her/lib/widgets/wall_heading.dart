import 'package:flutter/material.dart';
import '../constants.dart';
import '../theme/app_theme.dart';
import 'graffiti_accents.dart';

/// A section heading painted on the wall: marker title, brush stroke and
/// an optional plain subtitle. Used by the Gallery and Music walls.
class WallHeading extends StatelessWidget {
  final String title;
  final String? subtitle;

  const WallHeading({super.key, required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTheme.graffitiFont.copyWith(fontSize: 26)),
        const SizedBox(height: 2),
        const BrushUnderline(width: 96, thickness: 6),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          Text(
            subtitle!,
            style: AppTheme.body.copyWith(
              fontSize: 15,
              color: AppColors.secondaryText,
            ),
          ),
        ],
      ],
    );
  }
}
