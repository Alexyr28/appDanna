import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../constants.dart';
import '../theme/app_motion.dart';
import '../theme/app_theme.dart';
import 'graffiti_accents.dart';

class NavBarItemData {
  final IconData icon;
  final IconData? selectedIcon;
  final String label;

  const NavBarItemData({
    required this.icon,
    required this.label,
    this.selectedIcon,
  });
}

/// Underground tab bar: a dark blue concrete strip with a brush stroke on
/// top; the selected tab gets a spray-paint glow behind its icon and its
/// name in marker. Meant for a Scaffold with `extendBody: true`.
class AnimatedNavBar extends StatelessWidget {
  final List<NavBarItemData> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  const AnimatedNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF22446E), AppColors.deepBlue],
        ),
      ),
      child: CustomPaint(
        painter: _ConcretePainter(),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 58,
            child: Row(
              children: [
                for (var i = 0; i < items.length; i++)
                  Expanded(
                    child: _NavItem(
                      data: items[i],
                      isSelected: currentIndex == i,
                      seed: 50 + i,
                      onTap: () {
                        if (currentIndex != i) {
                          HapticFeedback.selectionClick();
                          onTap(i);
                        }
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Grain and faint cracks of a concrete strip, plus a wavy brush stroke
/// along the top edge. Fixed seed, so it never shimmers between frames.
class _ConcretePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(58);
    final count = (size.width * size.height / 90).clamp(200, 2500).toInt();
    for (var i = 0; i < count; i++) {
      final light = rnd.nextBool();
      canvas.drawCircle(
        Offset(rnd.nextDouble() * size.width, rnd.nextDouble() * size.height),
        0.4 + rnd.nextDouble() * 0.8,
        Paint()
          ..color = (light ? Colors.white : Colors.black)
              .withValues(alpha: 0.03 + rnd.nextDouble() * 0.05),
      );
    }

    final crack = Paint()
      ..color = Colors.black.withValues(alpha: 0.18)
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;
    for (var k = 0; k < 2; k++) {
      var p = Offset(size.width * (0.2 + 0.55 * k), size.height);
      final path = Path()..moveTo(p.dx, p.dy);
      for (var s = 0; s < 5; s++) {
        p += Offset(rnd.nextDouble() * 14 - 7, -size.height / 7);
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(path, crack);
    }

    // Brush stroke on the top edge.
    final top = Path()..moveTo(0, 1.5);
    for (double x = 0; x <= size.width; x += 12) {
      top.lineTo(x, 1.5 + math.sin(x / 37) * 0.9);
    }
    canvas.drawPath(
      top,
      Paint()
        ..color = AppColors.brightBlue
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_ConcretePainter oldDelegate) => false;
}

class _NavItem extends StatelessWidget {
  final NavBarItemData data;
  final bool isSelected;
  final int seed;
  final VoidCallback onTap;

  const _NavItem({
    required this.data,
    required this.isSelected,
    required this.seed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final idle = AppColors.iceBlue.withValues(alpha: 0.7);
    return Semantics(
      button: true,
      selected: isSelected,
      label: data.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        // FittedBox shrinks icon+label on very narrow phones instead of
        // overflowing — no width breakpoint to get wrong.
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 34,
                    height: 28,
                    child: Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: [
                        if (isSelected) ...[
                          Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.brightBlue
                                      .withValues(alpha: 0.85),
                                  blurRadius: 14,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                          ).animate().fadeIn(duration: AppMotion.fast).scaleXY(
                              begin: 0.5,
                              end: 1,
                              duration: AppMotion.base,
                              curve: Curves.easeOutBack),
                          Positioned(
                            left: -11,
                            top: -14,
                            child: SpraySplatter(size: 56, seed: seed),
                          ),
                        ],
                        Icon(
                          isSelected
                              ? (data.selectedIcon ?? data.icon)
                              : data.icon,
                          color: isSelected ? Colors.white : idle,
                          size: 24,
                        ).animate(target: isSelected ? 1 : 0).scaleXY(
                              begin: 1,
                              end: 1.1,
                              curve: Curves.easeOutBack,
                              duration: AppMotion.fast,
                            ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    data.label,
                    maxLines: 1,
                    style: isSelected
                        ? AppTheme.graffitiFont
                            .copyWith(fontSize: 11, color: Colors.white)
                        : AppTheme.caption.copyWith(
                            fontSize: 10.5,
                            color: idle,
                            fontWeight: FontWeight.w500,
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
