import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../constants.dart';
import '../theme/app_theme.dart';
import 'shimmer_image.dart';

/// A photo "pasted up" on a street wall: white poster paper, a slight
/// tilt, two strips of tape, a blue spray-paint outline with drips, and an
/// optional caption sticker. Tapping opens the photo full-screen.
class PasteUpPhoto extends StatelessWidget {
  final String image;
  final String? caption;

  /// Extra content printed on the paper under the photo (e.g. a memory's
  /// date, title and description).
  final Widget? note;

  /// Tilt in radians; use [PasteUpPhoto.tiltFor] for a stable per-index tilt.
  final double rotation;
  final Object heroTag;
  final int seed;

  const PasteUpPhoto({
    super.key,
    required this.image,
    required this.heroTag,
    this.caption,
    this.note,
    this.rotation = 0,
    this.seed = 1,
  });

  static const _tilts = [-2.2, 1.8, -1.2, 2.6, -2.8, 1.2, 2.2, -1.6];

  /// Deterministic, gently alternating tilt (in radians) for item [i].
  static double tiltFor(int i) => _tilts[i % _tilts.length] * math.pi / 180;

  @override
  Widget build(BuildContext context) {
    final paper = Stack(
      clipBehavior: Clip.none,
      children: [
        // Spray outline + drips, painted just outside the paper.
        Positioned(
          left: -7,
          top: -7,
          right: -7,
          bottom: -7,
          child: IgnorePointer(
            child: CustomPaint(painter: _SprayFramePainter(seed)),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(2),
            boxShadow: [
              BoxShadow(
                color: AppColors.deepBlue.withValues(alpha: 0.16),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
              BoxShadow(
                color: AppColors.deepBlue.withValues(alpha: 0.08),
                blurRadius: 2,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ShimmerImage(imageUrl: image, borderRadius: 1, heroTag: heroTag),
              if (note != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(6, 10, 6, 6),
                  child: note,
                ),
            ],
          ),
        ),
        const Positioned(top: -9, left: 10, child: TapeStrip(angle: -0.5)),
        Positioned(
          bottom: note == null ? -8 : null,
          top: note == null ? null : -9,
          right: 10,
          child: const TapeStrip(angle: 0.45),
        ),
      ],
    );

    return Transform.rotate(
      angle: rotation,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          paper,
          if (caption != null) ...[
            const SizedBox(height: 14),
            Transform.rotate(
              angle: -rotation * 1.6,
              child: _CaptionSticker(caption!),
            ),
          ],
        ],
      ),
    );
  }
}

/// A strip of translucent tape, for things pasted on the wall.
class TapeStrip extends StatelessWidget {
  final double angle;

  const TapeStrip({super.key, required this.angle});

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      child: Container(
        width: 46,
        height: 16,
        decoration: BoxDecoration(
          color: AppColors.iceBlue.withValues(alpha: 0.72),
          border: Border.symmetric(
            vertical: BorderSide(
                color: Colors.white.withValues(alpha: 0.6), width: 1.5),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.deepBlue.withValues(alpha: 0.08),
              blurRadius: 2,
            ),
          ],
        ),
      ),
    );
  }
}

class _CaptionSticker extends StatelessWidget {
  final String text;

  const _CaptionSticker(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepBlue.withValues(alpha: 0.10),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: AppTheme.body.copyWith(
          fontSize: 13,
          height: 1.3,
          color: AppColors.deepBlue,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

/// Soft blue spray stroke around a rectangle, a little overspray dust and
/// 2–3 paint drips running down from the bottom edge.
class _SprayFramePainter extends CustomPainter {
  final int seed;

  _SprayFramePainter(this.seed);

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(seed);
    final rect = (Offset.zero & size).deflate(2);
    const color = AppColors.brightBlue;

    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(4)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..color = color.withValues(alpha: 0.55)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.2),
    );

    // Overspray dust along the edges.
    final dust = Paint();
    final perimeter = 2 * (rect.width + rect.height);
    final count = (perimeter / 6).round();
    for (var i = 0; i < count; i++) {
      final d = rnd.nextDouble() * perimeter;
      final Offset onEdge;
      if (d < rect.width) {
        onEdge = Offset(rect.left + d, rect.top);
      } else if (d < rect.width + rect.height) {
        onEdge = Offset(rect.right, rect.top + d - rect.width);
      } else if (d < 2 * rect.width + rect.height) {
        onEdge = Offset(rect.right - (d - rect.width - rect.height), rect.bottom);
      } else {
        onEdge = Offset(rect.left, rect.bottom - (d - 2 * rect.width - rect.height));
      }
      final jitter = Offset((rnd.nextDouble() - 0.5) * 12, (rnd.nextDouble() - 0.5) * 12);
      dust.color = color.withValues(alpha: 0.12 + rnd.nextDouble() * 0.25);
      canvas.drawCircle(onEdge + jitter, 0.5 + rnd.nextDouble() * 1.1, dust);
    }

    // Drips from the bottom edge.
    final drips = 2 + rnd.nextInt(2);
    final drip = Paint()
      ..color = color.withValues(alpha: 0.6)
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < drips; i++) {
      final x = rect.left + rect.width * (0.12 + rnd.nextDouble() * 0.76);
      final len = 10 + rnd.nextDouble() * 18;
      drip.strokeWidth = 2 + rnd.nextDouble() * 1.4;
      canvas.drawLine(Offset(x, rect.bottom), Offset(x, rect.bottom + len), drip);
      canvas.drawCircle(Offset(x, rect.bottom + len), drip.strokeWidth * 0.85, drip);
    }
  }

  @override
  bool shouldRepaint(_SprayFramePainter old) => old.seed != seed;
}
