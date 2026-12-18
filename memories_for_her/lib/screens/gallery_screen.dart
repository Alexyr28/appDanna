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
import '../widgets/vault_chest.dart';
import '../widgets/wall_background.dart';

/// "Tu galería": her photos pasted up on a blue-grey street wall, in three
/// parts: her art (dance), her other self, and the chest of memories.
class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: WallBackground()),
        SafeArea(
          bottom: false,
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: PageColumn(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 28, bottom: 28),
                    child: const Align(
                      alignment: Alignment.centerLeft,
                      child: SectionTitle(
                        title: AppTexts.galleryTitle,
                        leadingIcon: Icons.collections_rounded,
                        subtitleChip: AppTexts.gallerySubtitle,
                      ),
                    )
                        .animate()
                        .fadeIn(duration: AppMotion.base, curve: AppMotion.curve)
                        .slideY(
                            begin: 0.03,
                            end: 0,
                            duration: AppMotion.base,
                            curve: AppMotion.curve),
                  ),
                ),
              ),
              const SliverToBoxAdapter(
                child: PageColumn(
                  child: _WallSection(
                    title: AppTexts.artTitle,
                    subtitle: AppTexts.artSubtitle,
                    photos: AppTexts.artPhotos,
                    heroPrefix: 'arte',
                    seed: 0,
                  ),
                ),
              ),
              const SliverToBoxAdapter(
                child: PageColumn(
                  child: _WallSection(
                    title: AppTexts.otherSelfTitle,
                    subtitle: AppTexts.otherSelfSubtitle,
                    photos: AppTexts.otherSelfPhotos,
                    heroPrefix: 'otra',
                    seed: 20,
                  ),
                ),
              ),
              const SliverToBoxAdapter(
                child: PageColumn(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _WallHeading(title: AppTexts.vaultTitle),
                      SizedBox(height: 18),
                      VaultChest(items: AppTexts.vaultItems),
                    ],
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: TagSignature()),
              const SliverToBoxAdapter(
                child: SizedBox(height: AppSpacing.navBarClearance),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Graffiti heading for a part of the wall: marker title + brush stroke.
class _WallHeading extends StatelessWidget {
  final String title;
  final String? subtitle;

  const _WallHeading({required this.title, this.subtitle});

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

/// One part of the wall: heading, a featured poster full width, then the
/// rest in pairs (a lone last one is centered).
class _WallSection extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<GalleryPhoto> photos;
  final String heroPrefix;
  final int seed;

  const _WallSection({
    required this.title,
    required this.subtitle,
    required this.photos,
    required this.heroPrefix,
    required this.seed,
  });

  Widget _poster(int i) => PasteUpPhoto(
        image: photos[i].image,
        caption: photos[i].caption,
        heroTag: '$heroPrefix-$i',
        rotation: PasteUpPhoto.tiltFor(seed + i),
        seed: seed + i + 1,
      );

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[
      FractionallySizedBox(widthFactor: 0.9, child: _poster(0)),
    ];
    for (var i = 1; i < photos.length; i += 2) {
      if (i + 1 < photos.length) {
        rows.add(Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _poster(i)),
            const SizedBox(width: 18),
            Expanded(
              child: Padding(
                // a little vertical offset so the pair doesn't look gridded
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

    return Padding(
      padding: const EdgeInsets.only(bottom: 44),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _WallHeading(title: title, subtitle: subtitle),
          const SizedBox(height: 26),
          for (var r = 0; r < rows.length; r++)
            Padding(
              padding: EdgeInsets.only(bottom: r == rows.length - 1 ? 0 : 30),
              child: Center(child: rows[r]),
            )
                .animate(delay: AppMotion.staggerStep * r)
                .fadeIn(duration: AppMotion.slow, curve: AppMotion.curve)
                .scaleXY(
                    begin: 1.03,
                    end: 1,
                    duration: AppMotion.slow,
                    curve: AppMotion.curve),
        ],
      ),
    );
  }
}
