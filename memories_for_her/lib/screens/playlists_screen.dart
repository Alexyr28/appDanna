import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../constants.dart';
import '../theme/app_motion.dart';
import '../theme/app_spacing.dart';
import '../widgets/decorative_header.dart';
import '../widgets/playlist_card.dart';
import '../widgets/section_title.dart';
import '../widgets/tag_signature.dart';

class PlaylistsScreen extends StatelessWidget {
  const PlaylistsScreen({super.key});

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
                    title: 'Canciones que me recuerdan a ti',
                    leadingIcon: Icons.music_note_rounded,
                    iconColor: AppColors.brightBlue,
                    subtitleChip: 'Recuerdame en ellas',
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
                  child: PlaylistCard(
                    playlist: AppTexts.playlists[index],
                    index: index,
                  ),
                );
              },
              childCount: AppTexts.playlists.length,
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
