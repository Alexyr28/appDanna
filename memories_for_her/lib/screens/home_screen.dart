import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../constants.dart';
import '../theme/app_motion.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import '../widgets/andean_pattern_divider.dart';
import '../widgets/graffiti_accents.dart';
import '../widgets/paste_up_photo.dart';
import '../widgets/tag_signature.dart';
import '../widgets/wall_background.dart';
import '../widgets/wall_heading.dart';

/// Portada para Danna, en el muro: su tag, su foto pegada como afiche, su
/// frase pintada, un mensaje a mano y stickers hacia cada sección.
class HomeScreen extends StatelessWidget {
  /// Switches the bottom-nav tab (index into MainScreen's screens).
  final ValueChanged<int>? onNavigate;

  const HomeScreen({super.key, this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 380;

    Widget enter(Widget child, int step) => child
        .animate(delay: AppMotion.staggerStep * step)
        .fadeIn(duration: AppMotion.slow, curve: AppMotion.curve)
        .slideY(
            begin: 0.03,
            end: 0,
            duration: AppMotion.slow,
            curve: AppMotion.curve);

    return Stack(
      children: [
        const Positioned.fill(child: WallBackground()),
        SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(
                top: 12, bottom: AppSpacing.navBarClearance),
            child: PageColumn(
              maxWidth: 520,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  enter(_Cover(narrow: narrow), 0),
                  const SizedBox(height: 22),
                  enter(
                    const FractionallySizedBox(
                      widthFactor: 0.94,
                      child: PasteUpPhoto(
                        image: AppTexts.homeHeroImage,
                        heroTag: 'home-hero',
                        rotation: -1.5 * math.pi / 180,
                        seed: 3,
                      ),
                    ),
                    1,
                  ),
                  const SizedBox(height: 34),
                  enter(const AndeanPatternDivider(), 2),
                  const SizedBox(height: 26),
                  enter(_Quote(narrow: narrow), 3),
                  const SizedBox(height: 26),
                  enter(_Welcome(narrow: narrow), 4),
                  const SizedBox(height: 34),
                  enter(_SectionStickers(onNavigate: onNavigate), 5),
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

class _Cover extends StatelessWidget {
  final bool narrow;

  const _Cover({required this.narrow});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppTexts.homeEyebrow.toUpperCase(),
            style: AppTheme.caption.copyWith(
              color: AppColors.brightBlue,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.6,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 10),
          // Su tag de grafiti en lugar del nombre escrito
          LayoutBuilder(
            builder: (context, c) => Image.asset(
              TagSignature.asset,
              width: c.maxWidth * (narrow ? 0.7 : 0.62),
              semanticLabel: 'Urqu',
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppTexts.welcomeSubtitle,
            style: AppTheme.graffitiFont.copyWith(
              fontSize: narrow ? 24 : 28,
              color: AppColors.brightBlue,
            ),
          ),
          const SizedBox(height: 2),
          const BrushUnderline(width: 150, thickness: 6),
        ],
      ),
    );
  }
}

/// Her phrase, sprayed on the wall.
class _Quote extends StatelessWidget {
  final bool narrow;

  const _Quote({required this.narrow});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        const SpraySplatter(size: 150, seed: 31),
        Transform.rotate(
          angle: -2 * math.pi / 180,
          child: Column(
            children: [
              Text(
                '“${AppTexts.homeQuote}”',
                textAlign: TextAlign.center,
                style: AppTheme.graffitiFont.copyWith(
                  fontSize: narrow ? 26 : 30,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 6),
              const Text('🌋', style: TextStyle(fontSize: 20)),
            ],
          ),
        ),
      ],
    );
  }
}

/// The welcome message, written by hand on the wall.
class _Welcome extends StatelessWidget {
  final bool narrow;

  const _Welcome({required this.narrow});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Transform.rotate(
          angle: 0.6 * math.pi / 180,
          child: Text(
            AppTexts.welcomeMessage.trim(),
            textAlign: TextAlign.center,
            style: AppTheme.handFont.copyWith(fontSize: narrow ? 20 : 22),
          ),
        ),
        const SizedBox(height: 14),
        const SprayHeart(),
      ],
    );
  }
}

class _SectionLink {
  final int tabIndex;
  final IconData icon;
  final String title;
  final String subtitle;

  const _SectionLink(this.tabIndex, this.icon, this.title, this.subtitle);
}

/// Stickers taped to the wall, two by two, leading to the other tabs.
class _SectionStickers extends StatelessWidget {
  final ValueChanged<int>? onNavigate;

  const _SectionStickers({this.onNavigate});

  static const _links = [
    _SectionLink(1, Icons.photo_library_rounded, AppTexts.navTimeline,
        AppTexts.homeMomentsSubtitle),
    _SectionLink(2, Icons.music_note_rounded, AppTexts.navPlaylists,
        AppTexts.homeMusicSubtitle),
    _SectionLink(3, Icons.mail_rounded, AppTexts.navLetter,
        AppTexts.homeLetterSubtitle),
    _SectionLink(4, Icons.local_florist_rounded, AppTexts.navWomenDay,
        AppTexts.homeWomenDaySubtitle),
  ];

  Widget _sticker(int i) => _SectionSticker(
        link: _links[i],
        tilt: PasteUpPhoto.tiltFor(i) * 0.8,
        onTap: onNavigate == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                onNavigate!(_links[i].tabIndex);
              },
      );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const WallHeading(title: AppTexts.homeSectionsTitle),
        const SizedBox(height: 26),
        for (var r = 0; r < _links.length; r += 2) ...[
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _sticker(r)),
                const SizedBox(width: 16),
                Expanded(child: _sticker(r + 1)),
              ],
            ),
          ),
          if (r + 2 < _links.length) const SizedBox(height: 26),
        ],
      ],
    );
  }
}

class _SectionSticker extends StatefulWidget {
  final _SectionLink link;
  final double tilt;
  final VoidCallback? onTap;

  const _SectionSticker({required this.link, required this.tilt, this.onTap});

  @override
  State<_SectionSticker> createState() => _SectionStickerState();
}

class _SectionStickerState extends State<_SectionSticker> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final link = widget.link;
    return Semantics(
      button: true,
      label: '${link.title}. ${link.subtitle}',
      excludeSemantics: true,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _pressed ? 0.96 : 1,
          duration: AppMotion.fast,
          curve: AppMotion.curve,
          child: Transform.rotate(
            angle: widget.tilt,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.deepBlue.withValues(alpha: 0.14),
                          blurRadius: 12,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 18, 14, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 40,
                        height: 40,
                        child: Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.center,
                          children: [
                            const Positioned(
                              left: -16,
                              top: -16,
                              child: SpraySplatter(size: 72, seed: 9),
                            ),
                            Container(
                              width: 40,
                              height: 40,
                              decoration: const BoxDecoration(
                                color: AppColors.deepBlue,
                                shape: BoxShape.circle,
                              ),
                              child:
                                  Icon(link.icon, color: Colors.white, size: 20),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        link.title,
                        style: AppTheme.graffitiFont.copyWith(fontSize: 17),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        link.subtitle,
                        style: AppTheme.handFont.copyWith(
                          fontSize: 17,
                          color: AppColors.secondaryText,
                          height: 1.15,
                        ),
                      ),
                    ],
                  ),
                ),
                const Positioned(
                  top: -8,
                  left: 0,
                  right: 0,
                  child: Center(child: TapeStrip(angle: -0.1)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
