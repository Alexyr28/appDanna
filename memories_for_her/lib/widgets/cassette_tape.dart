import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../constants.dart';
import '../theme/app_motion.dart';
import '../theme/app_theme.dart';
import 'paste_up_photo.dart';

/// A music section as a blue cassette taped to the wall: its title
/// hand-written on the label, two reels that spin when touched, a caption
/// on the lip and a chevron that turns when the section is [open].
class CassetteTape extends StatefulWidget {
  final String title;
  final String caption;
  final bool open;
  final VoidCallback onTap;
  final int index;

  const CassetteTape({
    super.key,
    required this.title,
    required this.caption,
    required this.open,
    required this.onTap,
    required this.index,
  });

  @override
  State<CassetteTape> createState() => _CassetteTapeState();
}

class _CassetteTapeState extends State<CassetteTape>
    with SingleTickerProviderStateMixin {
  late final AnimationController _reels = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  bool _pressed = false;

  @override
  void dispose() {
    _reels.dispose();
    super.dispose();
  }

  void _tap() {
    HapticFeedback.lightImpact();
    if (!MediaQuery.disableAnimationsOf(context)) {
      _reels.forward(from: 0);
    }
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      expanded: widget.open,
      label: '${widget.title}. ${widget.caption}',
      excludeSemantics: true,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: _tap,
        child: AnimatedScale(
          scale: _pressed ? 0.97 : 1,
          duration: AppMotion.fast,
          curve: AppMotion.curve,
          child: Transform.rotate(
            angle: PasteUpPhoto.tiltFor(widget.index + 1) * 0.8,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                _Shell(
                  title: widget.title,
                  caption: widget.caption,
                  open: widget.open,
                  reels: _reels,
                ),
                const Positioned(
                    top: -8, left: 18, child: TapeStrip(angle: -0.5)),
                const Positioned(
                    top: -8, right: 18, child: TapeStrip(angle: 0.45)),
              ],
            ),
          ),
        ),
      ),
    )
        .animate(delay: AppMotion.staggerStep * (widget.index + 1))
        .fadeIn(duration: AppMotion.slow, curve: AppMotion.curve)
        .slideY(
            begin: 0.05,
            end: 0,
            duration: AppMotion.slow,
            curve: AppMotion.curve);
  }
}

class _Shell extends StatelessWidget {
  final String title;
  final String caption;
  final bool open;
  final Animation<double> reels;

  const _Shell({
    required this.title,
    required this.caption,
    required this.open,
    required this.reels,
  });

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.58,
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF2A5283), AppColors.deepBlue],
          ),
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: AppColors.deepBlue.withValues(alpha: 0.28),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: LayoutBuilder(builder: (context, c) {
          final w = c.maxWidth;
          final h = c.maxHeight;
          return Stack(
            children: [
              // Screws.
              for (final a in const [
                Alignment(-0.95, -0.92),
                Alignment(0.95, -0.92),
                Alignment(-0.95, 0.92),
                Alignment(0.95, 0.92),
              ])
                Align(alignment: a, child: const _Screw()),
              // Paper label with the reel window cut in it.
              Positioned(
                left: w * 0.07,
                right: w * 0.07,
                top: h * 0.09,
                height: h * 0.64,
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFFBFCFE),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  padding: EdgeInsets.fromLTRB(10, h * 0.03, 10, 0),
                  child: Column(
                    children: [
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.handFont.copyWith(
                          fontSize: (h * 0.16).clamp(22.0, 28.0),
                          fontWeight: FontWeight.w700,
                          height: 1.05,
                        ),
                      ),
                      Container(
                        height: 2,
                        margin: const EdgeInsets.only(top: 2),
                        color: AppColors.brightBlue.withValues(alpha: 0.7),
                      ),
                      const Spacer(),
                      // Reel window.
                      Container(
                        width: w * 0.56,
                        height: h * 0.25,
                        decoration: BoxDecoration(
                          color: AppColors.deepBlue,
                          borderRadius: BorderRadius.circular(h),
                        ),
                        child: AnimatedBuilder(
                          animation: reels,
                          builder: (context, _) => CustomPaint(
                            painter: _ReelsPainter(
                                Curves.easeOut.transform(reels.value)),
                          ),
                        ),
                      ),
                      SizedBox(height: h * 0.04),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: w * 0.08,
                right: w * 0.2,
                bottom: h * 0.04,
                height: h * 0.2,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.handFont.copyWith(
                      fontSize: (h * 0.09).clamp(15.0, 19.0),
                      color: AppColors.iceBlue,
                      height: 1.05,
                    ),
                  ),
                ),
              ),
              Positioned(
                right: w * 0.05,
                bottom: h * 0.05,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.brightBlue,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: AnimatedRotation(
                    turns: open ? 0.5 : 0,
                    duration: AppMotion.base,
                    curve: AppMotion.curve,
                    child: const Icon(Icons.expand_more_rounded,
                        color: Colors.white, size: 26),
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _Screw extends StatelessWidget {
  const _Screw();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 7,
      height: 7,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.softBlue.withValues(alpha: 0.55),
      ),
    );
  }
}

/// Two reels with the tape between them; [t] (0→1) spins them two turns.
class _ReelsPainter extends CustomPainter {
  final double t;

  _ReelsPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.height * 0.36;
    final left = Offset(size.width * 0.24, size.height / 2);
    final right = Offset(size.width * 0.76, size.height / 2);

    // Tape wound on each reel and the strip between them.
    final wound = Paint()..color = const Color(0xFF0F2440);
    canvas.drawCircle(left, r * 1.15, wound);
    canvas.drawCircle(right, r * 0.85, wound);
    canvas.drawLine(
      Offset(left.dx, left.dy + r * 1.15),
      Offset(right.dx, right.dy + r * 0.85),
      Paint()
        ..color = const Color(0xFF0F2440)
        ..strokeWidth = 2,
    );

    final angle = t * math.pi * 4;
    for (final c in [left, right]) {
      canvas.drawCircle(c, r * 0.62, Paint()..color = AppColors.iceBlue);
      final spoke = Paint()
        ..color = AppColors.accentBlue
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round;
      for (var k = 0; k < 3; k++) {
        final a = angle + k * 2 * math.pi / 3;
        canvas.drawLine(
          c + Offset(math.cos(a), math.sin(a)) * r * 0.18,
          c + Offset(math.cos(a), math.sin(a)) * r * 0.55,
          spoke,
        );
      }
      canvas.drawCircle(c, r * 0.16, Paint()..color = AppColors.softBlue);
    }
  }

  @override
  bool shouldRepaint(_ReelsPainter old) => old.t != t;
}
