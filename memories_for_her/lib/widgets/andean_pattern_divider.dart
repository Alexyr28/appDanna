import 'package:flutter/material.dart';
import '../constants.dart';

/// Subtle Andean-textile accent: a row of stepped diamonds (chakana-like)
/// cycling through deep, accent and light blue (her favorite color). Purely decorative.
class AndeanPatternDivider extends StatelessWidget {
  final double height;
  final double opacity;

  const AndeanPatternDivider({super.key, this.height = 14, this.opacity = 0.7});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(painter: _AndeanPainter(opacity: opacity)),
      ),
    );
  }
}

class _AndeanPainter extends CustomPainter {
  final double opacity;

  _AndeanPainter({required this.opacity});

  static const _colors = [AppColors.deepBlue, AppColors.accentBlue, AppColors.lightBlue];

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    final step = h / 3; // stepped edge unit
    final unit = h * 1.6; // horizontal spacing per motif
    final count = (size.width / unit).floor();
    if (count <= 0) return;
    final startX = (size.width - count * unit) / 2 + unit / 2;
    final cy = h / 2;

    for (var i = 0; i < count; i++) {
      final cx = startX + i * unit;
      final color = _colors[i % _colors.length].withValues(alpha: opacity);
      final paint = Paint()..color = color;

      // Stepped diamond (chakana silhouette): 3 stacked bars.
      canvas.drawRect(
          Rect.fromCenter(center: Offset(cx, cy), width: step * 3, height: step), paint);
      canvas.drawRect(
          Rect.fromCenter(center: Offset(cx, cy - step), width: step, height: step), paint);
      canvas.drawRect(
          Rect.fromCenter(center: Offset(cx, cy + step), width: step, height: step), paint);

      // Small hollow center, like woven negative space.
      canvas.drawRect(
        Rect.fromCenter(center: Offset(cx, cy), width: step * 0.45, height: step * 0.45),
        Paint()..color = AppColors.cream,
      );

      // Tiny connecting dot between motifs.
      if (i < count - 1) {
        canvas.drawCircle(
          Offset(cx + unit / 2, cy),
          step * 0.22,
          Paint()..color = AppColors.secondaryText.withValues(alpha: 0.35),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_AndeanPainter oldDelegate) => oldDelegate.opacity != opacity;
}
