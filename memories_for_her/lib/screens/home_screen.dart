import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../constants.dart';
import '../theme/app_motion.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import '../widgets/andean_pattern_divider.dart';
import '../widgets/content_card.dart';
import '../widgets/graffiti_accents.dart';
import '../widgets/shimmer_image.dart';
import '../widgets/tag_signature.dart';

/// Portada para Danna: hero con su foto bailando, su frase, un mensaje y
/// accesos rápidos a cada sección.
class HomeScreen extends StatelessWidget {
  /// Switches the bottom-nav tab (index into MainScreen's screens).
  final ValueChanged<int>? onNavigate;

  const HomeScreen({super.key, this.onNavigate});

  static const _heroTag = 'home-hero';

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final narrow = width < 380;

    Widget enter(Widget child, int step) => child
        .animate(delay: AppMotion.staggerStep * step)
        .fadeIn(duration: AppMotion.slow, curve: AppMotion.curve)
        .slideY(begin: 0.03, end: 0, duration: AppMotion.slow, curve: AppMotion.curve);

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 12, bottom: AppSpacing.navBarClearance),
        child: PageColumn(
          maxWidth: 520,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              enter(_HeroCover(narrow: narrow, heroTag: _heroTag), 0),
              const SizedBox(height: 28),
              enter(const AndeanPatternDivider(), 2),
              const SizedBox(height: 22),
              enter(const _Quote(), 3),
              const SizedBox(height: 26),
              enter(
                ContentCard(
                  padding: const EdgeInsets.fromLTRB(22, 22, 22, 24),
                  child: Text(
                    AppTexts.welcomeMessage,
                    textAlign: TextAlign.center,
                    style: AppTheme.body.copyWith(height: 1.6),
                  ),
                ),
                4,
              ),
              const SizedBox(height: 32),
              enter(_SectionLinks(onNavigate: onNavigate), 5),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroCover extends StatelessWidget {
  final bool narrow;
  final Object heroTag;

  const _HeroCover({required this.narrow, required this.heroTag});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Título editorial arriba de la foto, para no tapar caras.
        Padding(
          padding: const EdgeInsets.only(left: 4, top: 16, bottom: 18),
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
              const SizedBox(height: 4),
              Text(
                AppTexts.welcomeSubtitle,
                style: AppTheme.scriptFont.copyWith(
                  fontSize: narrow ? 32 : 36,
                  color: AppColors.brightBlue,
                ),
              ),
            ],
          ),
        ),
        Semantics(
          image: true,
          label: 'Foto de Danna bailando',
          child: GestureDetector(
            onTap: () => FullScreenPhoto.open(context, AppTexts.homeHeroImage,
                heroTag: heroTag),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.deepBlue.withValues(alpha: 0.18),
                    blurRadius: 30,
                    offset: const Offset(0, 14),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: AspectRatio(
                  aspectRatio: 4 / 5,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Hero(
                        tag: heroTag,
                        child: Image.asset(
                          AppTexts.homeHeroImage,
                          fit: BoxFit.cover,
                          // Recorte de la foto cuadrada: cara y brazo en alto.
                          alignment: const Alignment(0.1, -0.2),
                        ),
                      ),
                      Positioned(
                        top: 14,
                        right: 14,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.25),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.open_in_full_rounded,
                              color: Colors.white, size: 16),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Quote extends StatelessWidget {
  const _Quote();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          '“${AppTexts.homeQuote}”',
          textAlign: TextAlign.center,
          style: AppTheme.scriptFont.copyWith(
            fontSize: 32,
            color: AppColors.darkText,
          ),
        ),
        const SizedBox(height: 6),
        const Text('🌋', style: TextStyle(fontSize: 20)),
      ],
    );
  }
}

class _SectionLink {
  final int tabIndex;
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;

  const _SectionLink(this.tabIndex, this.icon, this.color, this.title, this.subtitle);
}

/// iOS Settings–style grouped list linking to the other tabs.
class _SectionLinks extends StatelessWidget {
  final ValueChanged<int>? onNavigate;

  const _SectionLinks({this.onNavigate});

  static const _links = [
    _SectionLink(1, Icons.photo_library_rounded, AppColors.accentBlue,
        AppTexts.navTimeline, AppTexts.homeMomentsSubtitle),
    _SectionLink(2, Icons.music_note_rounded, AppColors.brightBlue,
        AppTexts.navPlaylists, AppTexts.homeMusicSubtitle),
    _SectionLink(3, Icons.mail_rounded, AppColors.deepBlue,
        AppTexts.navLetter, AppTexts.homeLetterSubtitle),
    _SectionLink(4, Icons.local_florist_rounded, AppColors.lightBlue,
        AppTexts.navWomenDay, AppTexts.homeWomenDaySubtitle),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 16, bottom: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppTexts.homeSectionsTitle.toUpperCase(),
                style: AppTheme.caption.copyWith(letterSpacing: 0.8),
              ),
              const SizedBox(height: 2),
              const BrushUnderline(width: 70, thickness: 4),
            ],
          ),
        ),
        ContentCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (var i = 0; i < _links.length; i++) ...[
                _LinkRow(
                  link: _links[i],
                  onTap: onNavigate == null
                      ? null
                      : () {
                          HapticFeedback.selectionClick();
                          onNavigate!(_links[i].tabIndex);
                        },
                ),
                if (i < _links.length - 1)
                  const Padding(
                    padding: EdgeInsets.only(left: 62),
                    child: Divider(height: 0.5, thickness: 0.5, color: AppColors.separator),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _LinkRow extends StatelessWidget {
  final _SectionLink link;
  final VoidCallback? onTap;

  const _LinkRow({required this.link, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        highlightColor: AppColors.cream,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: link.color,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(link.icon, color: Colors.white, size: 18),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      link.title,
                      style: AppTheme.body.copyWith(
                          fontSize: 16, fontWeight: FontWeight.w500, height: 1.3),
                    ),
                    Text(link.subtitle, style: AppTheme.caption),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded,
                  color: Color(0xFFC7C7CC), size: 22),
            ],
          ),
        ),
      ),
    );
  }
}
