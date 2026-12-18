import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../constants.dart';
import '../theme/app_motion.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import '../widgets/content_card.dart';
import '../widgets/decorative_accent_row.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final width = MediaQuery.sizeOf(context).width;
    final titleSize = width < 380 ? 34.0 : 40.0;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0, 0.55],
          colors: [Color(0xFFFFF3F6), AppColors.cream],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: AppSpacing.navBarClearance),
          child: PageColumn(
            child: Column(
              children: [
                SizedBox(height: width < 380 ? 40 : 64),
                // Corazón que late suavemente
                _BeatingHeart(beat: !reduceMotion)
                    .animate()
                    .fadeIn(duration: AppMotion.slow, curve: AppMotion.curve)
                    .scaleXY(begin: 0.8, end: 1, duration: AppMotion.slow, curve: Curves.easeOutBack),
                const SizedBox(height: 28),
                Text(
                  AppTexts.welcomeTitle,
                  textAlign: TextAlign.center,
                  style: AppTheme.headingFont.copyWith(
                    fontSize: titleSize,
                    letterSpacing: -1,
                  ),
                )
                    .animate(delay: AppMotion.staggerStep)
                    .fadeIn(duration: AppMotion.slow, curve: AppMotion.curve)
                    .slideY(begin: 0.03, end: 0, duration: AppMotion.slow, curve: AppMotion.curve),
                const SizedBox(height: 2),
                Text(
                  AppTexts.welcomeSubtitle,
                  textAlign: TextAlign.center,
                  style: AppTheme.scriptFont.copyWith(
                    fontSize: titleSize + 14,
                    color: AppColors.rose,
                  ),
                )
                    .animate(delay: AppMotion.staggerStep * 3)
                    .fadeIn(duration: AppMotion.slow, curve: AppMotion.curve)
                    .slideY(begin: 0.03, end: 0, duration: AppMotion.slow, curve: AppMotion.curve),
                const SizedBox(height: 28),
                const DecorativeAccentRow(icon: Icons.favorite)
                    .animate(delay: AppMotion.staggerStep * 4)
                    .fadeIn(duration: AppMotion.slow),
                const SizedBox(height: 36),
                ContentCard(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
                  child: Column(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.accentBlue.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.auto_stories_rounded,
                          size: 22,
                          color: AppColors.accentBlue,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        AppTexts.welcomeMessage,
                        textAlign: TextAlign.center,
                        style: AppTheme.body.copyWith(height: 1.6),
                      ),
                    ],
                  ),
                )
                    .animate(delay: AppMotion.staggerStep * 5)
                    .fadeIn(duration: AppMotion.slow, curve: AppMotion.curve)
                    .slideY(begin: 0.03, end: 0, duration: AppMotion.slow, curve: AppMotion.curve),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BeatingHeart extends StatelessWidget {
  final bool beat;

  const _BeatingHeart({required this.beat});

  @override
  Widget build(BuildContext context) {
    final heart = Container(
      width: 76,
      height: 76,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.blush, AppColors.rose],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.rose.withValues(alpha: 0.35),
            blurRadius: 28,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: const Icon(Icons.favorite_rounded, color: Colors.white, size: 34),
    );

    if (!beat) return heart;
    return heart
        .animate(onPlay: (c) => c.repeat())
        .scaleXY(begin: 1, end: 1.07, duration: 380.ms, curve: Curves.easeOut)
        .then()
        // flutter_animate compounds chained scales: this one undoes the first.
        .scaleXY(begin: 1, end: 1 / 1.07, duration: 380.ms, curve: Curves.easeIn)
        .then(delay: 900.ms);
  }
}
