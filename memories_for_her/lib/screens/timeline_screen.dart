import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../constants.dart';
import '../theme/app_motion.dart';
import '../theme/app_spacing.dart';
import '../widgets/decorative_header.dart';
import '../widgets/section_title.dart';
import '../widgets/tag_signature.dart';
import '../widgets/timeline_tile.dart';

class TimelineScreen extends StatelessWidget {
  const TimelineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: PageColumn(
              child: Padding(
                padding: const EdgeInsets.only(top: 28, bottom: 24),
                child: const DecorativeHeader(
                  child: SectionTitle(
                    title: 'Cápsula del Tiempo',
                    leadingIcon: Icons.photo_library_rounded,
                    subtitleChip: 'Nuestros momentos favoritos',
                  ),
                )
                    .animate()
                    .fadeIn(duration: AppMotion.base, curve: AppMotion.curve)
                    .slideY(begin: 0.03, end: 0, duration: AppMotion.base, curve: AppMotion.curve),
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                return PageColumn(
                  child: TimelineTile(
                    item: AppTexts.timelineItems[index],
                    index: index,
                    isFirst: index == 0,
                    isLast: index == AppTexts.timelineItems.length - 1,
                  ),
                );
              },
              childCount: AppTexts.timelineItems.length,
            ),
          ),
          const SliverToBoxAdapter(child: TagSignature()),
          const SliverToBoxAdapter(
            child: SizedBox(height: AppSpacing.navBarClearance),
          ),
        ],
      ),
    );
  }
}
