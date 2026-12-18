import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../constants.dart';
import '../theme/app_motion.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import '../widgets/graffiti_accents.dart';
import '../widgets/paste_up_photo.dart';
import '../widgets/section_title.dart';
import '../widgets/tag_signature.dart';
import '../widgets/wall_background.dart';

/// International Women's Day, underground style: her illustrations pasted
/// up on the wall and the message written on it by hand.
class WomenDayScreen extends StatelessWidget {
  const WomenDayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: WallBackground()),
        SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(
                top: 28, bottom: AppSpacing.navBarClearance),
            child: PageColumn(
              maxWidth: 600,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: SectionTitle(
                      title: AppTexts.womenDayTitle,
                      leadingIcon: Icons.local_florist_rounded,
                      iconColor: AppColors.brightBlue,
                      subtitleChip: AppTexts.womenDaySubtitle,
                    ),
                  )
                      .animate()
                      .fadeIn(duration: AppMotion.base, curve: AppMotion.curve)
                      .slideY(
                          begin: 0.03,
                          end: 0,
                          duration: AppMotion.base,
                          curve: AppMotion.curve),
                  const SizedBox(height: 28),
                  const _Collage(),
                  const SizedBox(height: 44),
                  const _WallMessage(),
                  const SizedBox(height: 30),
                  const Center(child: _HappyDaySticker()),
                  const TagSignature(),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Her illustrations as paste-ups: the first one featured, then in pairs.
/// They keep their own (lilac) colors on purpose.
class _Collage extends StatelessWidget {
  const _Collage();

  static const List<String> _images = [
    'assets/images/dannaAmor1.png',
    'assets/images/dannaAmor2.png',
    'assets/images/dannaAmor3.png',
    'assets/images/dannaAmor4.png',
    'assets/images/dannaAmor5.png',
  ];

  Widget _poster(int i) => PasteUpPhoto(
        image: _images[i],
        heroTag: 'mujer-$i',
        rotation: PasteUpPhoto.tiltFor(i + 5),
        seed: 40 + i,
      );

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[
      FractionallySizedBox(widthFactor: 0.9, child: _poster(0)),
    ];
    for (var i = 1; i < _images.length; i += 2) {
      if (i + 1 < _images.length) {
        rows.add(Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _poster(i)),
            const SizedBox(width: 18),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 22),
                child: _poster(i + 1),
              ),
            ),
          ],
        ));
      } else {
        rows.add(FractionallySizedBox(widthFactor: 0.62, child: _poster(i)));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var r = 0; r < rows.length; r++)
          Padding(
            padding: EdgeInsets.only(bottom: r == rows.length - 1 ? 0 : 30),
            child: Center(child: rows[r]),
          )
              .animate(delay: AppMotion.staggerStep * (r + 1))
              .fadeIn(duration: AppMotion.slow, curve: AppMotion.curve)
              .scaleXY(
                  begin: 1.03,
                  end: 1,
                  duration: AppMotion.slow,
                  curve: AppMotion.curve),
      ],
    );
  }
}

/// The message written by hand on the wall; the last line is highlighted
/// with a brush stroke.
class _WallMessage extends StatelessWidget {
  const _WallMessage();

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 380;
    final baseSize = narrow ? 20.0 : 22.0;
    final hand = AppTheme.handFont.copyWith(fontSize: baseSize);
    final paragraphs = AppTexts.womenDayMessage
        .trim()
        .split(RegExp(r'\n\s*\n'))
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList();

    final children = <Widget>[];
    for (var i = 0; i < paragraphs.length; i++) {
      final isLast = i == paragraphs.length - 1;
      final tilt = (i.isEven ? -0.6 : 0.6) * math.pi / 180;
      Widget w = Text(
        paragraphs[i],
        style: isLast
            ? hand.copyWith(fontSize: baseSize + 4, fontWeight: FontWeight.w700)
            : hand,
      );
      if (isLast) {
        w = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [w, const BrushUnderline(width: 180, thickness: 6)],
        );
      }
      children.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Transform.rotate(angle: tilt, child: w),
          ),
        )
            .animate(delay: AppMotion.staggerStep * math.min(i + 2, 8))
            .fadeIn(duration: AppMotion.slow, curve: AppMotion.curve),
      );
      if (i == 1) {
        children.add(const Padding(
          padding: EdgeInsets.only(bottom: 14),
          child: Center(child: SprayHeart()),
        ));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }
}

/// "Feliz Día de la Mujer" as a sprayed sticker taped to the wall.
class _HappyDaySticker extends StatelessWidget {
  const _HappyDaySticker();

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -3 * math.pi / 180,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          const Positioned(
            left: -30,
            top: -30,
            child: SpraySplatter(size: 120, seed: 23),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.deepBlue,
              borderRadius: BorderRadius.circular(6),
              boxShadow: [
                BoxShadow(
                  color: AppColors.deepBlue.withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Text(
              'Feliz Día de la Mujer',
              style: AppTheme.graffitiFont
                  .copyWith(fontSize: 20, color: Colors.white),
            ),
          ),
          const Positioned(top: -9, child: TapeStrip(angle: 0.08)),
        ],
      ),
    )
        .animate(delay: AppMotion.staggerStep * 8)
        .fadeIn(duration: AppMotion.slow, curve: AppMotion.curve)
        .scaleXY(
            begin: 0.9,
            end: 1,
            duration: AppMotion.slow,
            curve: Curves.easeOutBack);
  }
}
