import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../constants.dart';
import '../theme/app_motion.dart';
import '../theme/app_theme.dart';
import 'content_card.dart';
import 'shimmer_image.dart';

/// One memory on the timeline: a slim rail (dot + hairline that always
/// matches the card's height) and a clean photo card.
class TimelineTile extends StatelessWidget {
  final TimelineItem item;
  final int index;
  final bool isFirst;
  final bool isLast;

  const TimelineTile({
    super.key,
    required this.item,
    required this.index,
    this.isFirst = false,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Carril: punto + línea que se estira con la tarjeta
          SizedBox(
            width: 18,
            child: Column(
              children: [
                const SizedBox(height: 22),
                Container(
                  width: 11,
                  height: 11,
                  decoration: BoxDecoration(
                    color: isLast ? AppColors.brightBlue : AppColors.accentBlue,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: (isLast ? AppColors.brightBlue : AppColors.accentBlue)
                            .withValues(alpha: 0.35),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Container(
                    width: 1.5,
                    margin: const EdgeInsets.only(top: 6),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: isLast
                            ? [
                                AppColors.brightBlue.withValues(alpha: 0.4),
                                AppColors.brightBlue.withValues(alpha: 0),
                              ]
                            : [
                                AppColors.accentBlue.withValues(alpha: 0.35),
                                AppColors.accentBlue.withValues(alpha: 0.12),
                              ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: ContentCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 2, 4, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.date.toUpperCase(),
                            style: AppTheme.caption.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.8,
                              color: AppColors.accentBlue,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.title,
                            style: AppTheme.headingFont.copyWith(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.4,
                              height: 1.25,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ShimmerImage(imageUrl: item.imageUrl),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 12, 4, 2),
                      child: Text(
                        item.description,
                        style: AppTheme.body.copyWith(
                          fontSize: 15,
                          height: 1.5,
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    )
        .animate(delay: AppMotion.staggerStep * (index.clamp(0, 3)))
        .fadeIn(duration: AppMotion.slow, curve: AppMotion.curve)
        .slideY(begin: 0.04, end: 0, duration: AppMotion.slow, curve: AppMotion.curve);
  }
}
