import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../constants.dart';
import '../theme/app_motion.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import '../widgets/content_card.dart';
import '../widgets/decorative_accent_row.dart';
import '../widgets/tag_signature.dart';

class LetterScreen extends StatelessWidget {
  const LetterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 380;

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 28, bottom: AppSpacing.navBarClearance),
        child: PageColumn(
          maxWidth: 600,
          child: Column(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.brightBlue.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.mail_rounded,
                    color: AppColors.brightBlue, size: 24),
              )
                  .animate()
                  .fadeIn(duration: AppMotion.base, curve: AppMotion.curve)
                  .scaleXY(begin: 0.85, end: 1, duration: AppMotion.slow, curve: Curves.easeOutBack),
              const SizedBox(height: 14),
              Text(
                AppTexts.letterTitle,
                textAlign: TextAlign.center,
                style: AppTheme.scriptFont.copyWith(
                  fontSize: narrow ? 40 : 46,
                  color: AppColors.darkText,
                ),
              )
                  .animate(delay: AppMotion.staggerStep)
                  .fadeIn(duration: AppMotion.slow, curve: AppMotion.curve)
                  .slideY(begin: 0.03, end: 0, duration: AppMotion.slow, curve: AppMotion.curve),
              const SizedBox(height: 28),
              // Hoja de papel
              ContentCard(
                padding: EdgeInsets.fromLTRB(
                    narrow ? 20 : 28, 24, narrow ? 20 : 28, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const HeartDivider(),
                    const SizedBox(height: 8),
                    Text(
                      AppTexts.letterContent.trim(),
                      style: AppTheme.body.copyWith(height: 1.7),
                    ),
                    const SizedBox(height: 28),
                    const HeartDivider(),
                  ],
                ),
              )
                  .animate(delay: AppMotion.staggerStep * 3)
                  .fadeIn(duration: AppMotion.slow, curve: AppMotion.curve)
                  .slideY(begin: 0.03, end: 0, duration: AppMotion.slow, curve: AppMotion.curve),
              const SizedBox(height: 28),
              // Firma
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      AppTexts.letterSignature,
                      textAlign: TextAlign.center,
                      style: AppTheme.scriptFont.copyWith(
                        fontSize: 32,
                        color: AppColors.accentBlue,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Icon(Icons.favorite_rounded,
                      color: AppColors.brightBlue, size: 20),
                ],
              )
                  .animate(delay: AppMotion.staggerStep * 5)
                  .fadeIn(duration: AppMotion.slow, curve: AppMotion.curve),
              const TagSignature(),
            ],
          ),
        ),
      ),
    );
  }
}
