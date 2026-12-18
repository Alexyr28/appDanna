import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../constants.dart';

/// Hand-drawn marker stroke: slightly wavy, thick in the middle with
/// tapered ends. Sits under section titles.
class BrushUnderline extends StatelessWidget {
  final double width;
  final double thickness;
  final Color color;

  const BrushUnderline({
    super.key,
    this.width = 120,
    this.thickness = 7,
    this.color = AppColors.brightBlue,
  });

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        height: thickness + 6,
        child: CustomPaint(painter: _BrushPainter(thickness, color)),
      ),
    );
  }
}

class _BrushPainter extends CustomPainter {
  final double thickness;
  final Color color;

  _BrushPainter(this.thickness, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    const steps = 40;
    final top = <Offset>[];
    final bottom = <Offset>[];
    final midY = size.height / 2;
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      final x = t * size.width;
      // gentle wave, rising slightly to the right like a quick swipe
      final y = midY + math.sin(t * math.pi * 1.4) * 1.6 - t * 1.5;
      // thick middle, tapered ends (a bit blunter at the start)
      final w = thickness * math.pow(math.sin(math.pi * (0.08 + t * 0.92)), 0.6);
      top.add(Offset(x, y - w / 2));
      bottom.add(Offset(x, y + w / 2));
    }
    final path = Path()..moveTo(top.first.dx, top.first.dy);
    for (final p in top.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    for (final p in bottom.reversed) {
      path.lineTo(p.dx, p.dy);
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color.withValues(alpha: 0.85));

    // dry-brush streak for texture
    canvas.drawLine(
      Offset(size.width * 0.18, midY + 0.4),
      Offset(size.width * 0.72, midY - 0.8),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.35)
        ..strokeWidth = 0.8,
    );
  }

  @override
  bool shouldRepaint(_BrushPainter old) =>
      old.thickness != thickness || old.color != color;
}

/// Spray-paint dust: soft blue dots scattered around a center, denser in
/// the middle. Fixed seed so it never "jumps" between rebuilds.
class SpraySplatter extends StatelessWidget {
  final double size;
  final int seed;

  const SpraySplatter({super.key, this.size = 90, this.seed = 7});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: IgnorePointer(
        child: SizedBox(
          width: size,
          height: size,
          child: CustomPaint(painter: _SprayPainter(seed)),
        ),
      ),
    );
  }
}

class _SprayPainter extends CustomPainter {
  final int seed;

  _SprayPainter(this.seed);

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(seed);
    final c = size.center(Offset.zero);
    final maxR = size.shortestSide / 2;
    const colors = [AppColors.lightBlue, AppColors.softBlue, AppColors.brightBlue];
    for (var i = 0; i < 140; i++) {
      // bias radius toward the center
      final r = maxR * math.pow(rnd.nextDouble(), 1.7);
      final a = rnd.nextDouble() * math.pi * 2;
      final dot = 0.6 + rnd.nextDouble() * (r < maxR * 0.4 ? 2.2 : 1.2);
      final alpha = 0.15 + rnd.nextDouble() * 0.2;
      canvas.drawCircle(
        c + Offset(math.cos(a) * r, math.sin(a) * r),
        dot,
        Paint()..color = colors[i % colors.length].withValues(alpha: alpha),
      );
    }
  }

  @override
  bool shouldRepaint(_SprayPainter old) => old.seed != seed;
}

/// A small blue heart sprayed on the wall, with dust around it — a pause
/// between paragraphs written on the wall.
class SprayHeart extends StatelessWidget {
  const SprayHeart({super.key});

  @override
  Widget build(BuildContext context) {
    return const ExcludeSemantics(
      child: SizedBox(
        width: 60,
        height: 44,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Positioned(
                left: -6, top: -14, child: SpraySplatter(size: 72, seed: 19)),
            Icon(Icons.favorite_rounded,
                color: AppColors.brightBlue, size: 24),
          ],
        ),
      ),
    );
  }
}
