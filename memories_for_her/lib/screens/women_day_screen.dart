import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../constants.dart';
import '../theme/app_motion.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import '../widgets/content_card.dart';
import '../widgets/decorative_header.dart';
import '../widgets/section_title.dart';
import '../widgets/shimmer_image.dart';

class WomenDayScreen extends StatefulWidget {
  const WomenDayScreen({super.key});

  @override
  State<WomenDayScreen> createState() => _WomenDayScreenState();
}

class _WomenDayScreenState extends State<WomenDayScreen>
    with SingleTickerProviderStateMixin {
  // Bespoke sequenced intro (rose burst + "Gracias" fade) — kept as a
  // hand-rolled AnimationController since it drives a single shared
  // timeline across multiple stages that flutter_animate's effect
  // chaining doesn't express more simply than this already does.
  late AnimationController _roseController;
  late Animation<double> _roseScale;
  late Animation<double> _roseOpacity;

  @override
  void initState() {
    super.initState();
    _roseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    );
    _roseScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _roseController,
        curve: const Interval(0.0, 0.4, curve: Curves.elasticOut),
      ),
    );
    _roseOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _roseController,
        curve: const Interval(0.0, 0.3, curve: Curves.easeOut),
      ),
    );
    _roseController.forward();
  }

  @override
  void dispose() {
    _roseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 900;

              return SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: AppSpacing.navBarClearance),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1100),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.gutter(context)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 28),
                          const _WomenDayHeader(),
                          const SizedBox(height: 24),
                          if (isWide)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Expanded(
                                  flex: 3,
                                  child: _WomenDayCollage(),
                                ),
                                SizedBox(width: 32),
                                Expanded(
                                  flex: 2,
                                  child: _WomenDayMessageCard(),
                                ),
                              ],
                            )
                          else
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _WomenDayCollage(),
                                SizedBox(height: 20),
                                _WomenDayMessageCard(),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        // Animación rosa + gracias al entrar
        AnimatedBuilder(
          animation: _roseController,
          builder: (context, child) {
            if (_roseController.value >= 0.95) return const SizedBox.shrink();
            final opacity = _roseController.value < 0.7
                ? _roseOpacity.value
                : (1.0 - (_roseController.value - 0.7) / 0.25);
            return IgnorePointer(
              child: Container(
                color: Colors.black.withValues(alpha: 0.3 * opacity),
                child: Center(
                  child: Opacity(
                    opacity: opacity,
                    child: ScaleTransition(
                      scale: _roseScale,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 6,
                            runSpacing: 6,
                            children: List.generate(
                              24,
                              (i) => Text(
                                '🌹',
                                style: TextStyle(
                                  fontSize: 28.0 + (i % 4) * 12,
                                  height: 1.2,
                                  shadows: [
                                    Shadow(
                                      color: Colors.white.withValues(alpha: 0.5),
                                      blurRadius: 12,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'Gracias',
                            style: AppTheme.scriptFont.copyWith(
                              fontSize: 52,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              shadows: [
                                Shadow(
                                  color: const Color(0xFF6A4C93),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _WomenDayHeader extends StatelessWidget {
  const _WomenDayHeader();

  @override
  Widget build(BuildContext context) {
    // Paleta propia (morado/dorado), intencionalmente distinta del azul
    const Color purple = Color(0xFF6A4C93);
    const Color softPink = Color(0xFFF7CAD0);
    const Color softGold = Color(0xFFF6D365);

    return DecorativeHeader(
      borderRadius: 24,
      gradientColors: const [purple, Color(0xFFB088C9), softPink],
      shadowColor: purple.withValues(alpha: 0.25),
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.local_florist_rounded,
                color: Colors.white, size: 22),
          ),
          const SizedBox(height: 14),
          SectionTitle(
            title: AppTexts.womenDayTitle,
            alignment: CrossAxisAlignment.center,
            titleStyle: AppTheme.scriptFont.copyWith(
              fontSize: 44,
              color: Colors.white,
            ),
            subtitleText: AppTexts.womenDaySubtitle,
            subtitleTextColor: Colors.white.withValues(alpha: 0.85),
          ),
          const SizedBox(height: 16),
          Container(
            width: 56,
            height: 2,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [softGold, Colors.white]),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(duration: AppMotion.base, curve: AppMotion.curve)
        .slideY(begin: 0.03, end: 0, duration: AppMotion.base, curve: AppMotion.curve);
  }
}

/// Illustrations in a tidy grid: 2 columns on phones (first one spans the
/// full width as a hero), 3 on wide layouts. Each opens full-screen.
class _WomenDayCollage extends StatelessWidget {
  const _WomenDayCollage();

  static const List<String> _imagePaths = [
    'assets/images/dannaAmor1.png',
    'assets/images/dannaAmor2.png',
    'assets/images/dannaAmor3.png',
    'assets/images/dannaAmor4.png',
    'assets/images/dannaAmor5.png',
  ];

  @override
  Widget build(BuildContext context) {
    const gap = 10.0;
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final half = (w - gap) / 2;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (var i = 0; i < _imagePaths.length; i++)
              SizedBox(
                width: i == 0 ? w : half,
                child: ShimmerImage(
                  imageUrl: _imagePaths[i],
                  borderRadius: 18,
                  aspectRatio: 1,
                ),
              )
                  .animate(delay: AppMotion.staggerStep * i)
                  .fadeIn(duration: AppMotion.slow, curve: AppMotion.curve)
                  .scaleXY(begin: 0.97, end: 1, duration: AppMotion.slow, curve: AppMotion.curve),
          ],
        );
      },
    );
  }
}

class _WomenDayMessageCard extends StatelessWidget {
  const _WomenDayMessageCard();

  @override
  Widget build(BuildContext context) {
    const Color purple = Color(0xFF6A4C93);
    const Color softGold = Color(0xFFF6D365);

    return ContentCard(
      shadowColor: purple,
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.format_quote_rounded,
                  color: purple.withValues(alpha: 0.35), size: 22),
              const SizedBox(width: 6),
              const Icon(Icons.star_rounded, color: softGold, size: 20),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            AppTexts.womenDayMessage.trim(),
            textAlign: TextAlign.center,
            style: AppTheme.body.copyWith(height: 1.65),
          ),
          const SizedBox(height: 22),
          Align(
            alignment: Alignment.center,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [softGold, purple]),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                'Feliz Día de la Mujer',
                style: AppTheme.body.copyWith(
                  fontSize: 15,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    )
        .animate(delay: AppMotion.staggerStep * 3)
        .fadeIn(duration: AppMotion.base, curve: AppMotion.curve)
        .slideY(begin: 0.03, end: 0, duration: AppMotion.base, curve: AppMotion.curve);
  }
}
