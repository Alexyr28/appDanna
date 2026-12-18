import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Blue-grey concrete street wall: soft gradient, fixed-seed grain, damp
/// patches and a few hairline cracks. Painted once behind the gallery.
class WallBackground extends StatelessWidget {
  const WallBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return const ExcludeSemantics(
      child: IgnorePointer(
        child: RepaintBoundary(
          child: CustomPaint(painter: _WallPainter(), size: Size.infinite),
        ),
      ),
    );
  }
}

class _WallPainter extends CustomPainter {
  const _WallPainter();

  static const _base = Color(0xFFE9EEF5);
  static const _baseLow = Color(0xFFDDE5EF);
  static const _ink = Color(0xFF1B3A5F);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_base, _baseLow],
        ).createShader(rect),
    );

    final rnd = math.Random(24);

    // Damp patches: big blurred blobs, barely there.
    for (var i = 0; i < 6; i++) {
      final c = Offset(rnd.nextDouble() * size.width,
          rnd.nextDouble() * size.height);
      canvas.drawCircle(
        c,
        80 + rnd.nextDouble() * 140,
        Paint()
          ..color = _ink.withValues(alpha: 0.025 + rnd.nextDouble() * 0.02)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 60),
      );
    }

    // Concrete grain, density scaled to the area so tall pages stay even.
    final dots = (size.width * size.height / 260).clamp(800, 9000).toInt();
    final dark = Paint();
    final light = Paint();
    for (var i = 0; i < dots; i++) {
      final p = Offset(rnd.nextDouble() * size.width,
          rnd.nextDouble() * size.height);
      final r = 0.5 + rnd.nextDouble() * 0.7;
      if (rnd.nextBool()) {
        dark.color = _ink.withValues(alpha: 0.03 + rnd.nextDouble() * 0.05);
        canvas.drawCircle(p, r, dark);
      } else {
        light.color = Colors.white.withValues(alpha: 0.25 + rnd.nextDouble() * 0.3);
        canvas.drawCircle(p, r, light);
      }
    }

    // Hairline cracks.
    final crack = Paint()
      ..color = _ink.withValues(alpha: 0.10)
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;
    final cracks = (size.height / 700).ceil().clamp(2, 8);
    for (var i = 0; i < cracks; i++) {
      var p = Offset(rnd.nextDouble() * size.width,
          rnd.nextDouble() * size.height);
      final path = Path()..moveTo(p.dx, p.dy);
      var angle = rnd.nextDouble() * math.pi * 2;
      for (var s = 0; s < 9; s++) {
        angle += (rnd.nextDouble() - 0.5) * 0.9;
        p += Offset(math.cos(angle), math.sin(angle)) * (8 + rnd.nextDouble() * 12);
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(path, crack);
    }
  }

  @override
  bool shouldRepaint(_WallPainter oldDelegate) => false;
}
