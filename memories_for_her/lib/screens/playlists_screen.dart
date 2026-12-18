import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../constants.dart';
import '../theme/app_motion.dart';
import '../theme/app_spacing.dart';
import '../widgets/section_title.dart';
import '../widgets/song_list_reveal.dart';
import '../widgets/tag_signature.dart';
import '../widgets/wall_background.dart';

class _SongSection {
  final String title;
  final String subtitle;
  final List<SongLink> songs;

  const _SongSection(this.title, this.subtitle, this.songs);
}

/// Her songs on the wall: each section is a cassette that unfolds its
/// list of titles. A section with no songs is not shown.
class PlaylistsScreen extends StatelessWidget {
  const PlaylistsScreen({super.key});

  static const _sections = [
    _SongSection(AppTexts.memorySongsTitle, AppTexts.memorySongsSubtitle,
        AppTexts.memorySongs),
    _SongSection(AppTexts.danceSongsTitle, AppTexts.danceSongsSubtitle,
        AppTexts.danceSongs),
  ];

  @override
  Widget build(BuildContext context) {
    final sections = _sections.where((s) => s.songs.isNotEmpty).toList();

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
                    padding: const EdgeInsets.only(top: 28, bottom: 24),
                    child: const Align(
                      alignment: Alignment.centerLeft,
                      child: SectionTitle(
                        title: AppTexts.songsTitle,
                        leadingIcon: Icons.music_note_rounded,
                        iconColor: AppColors.brightBlue,
                        subtitleChip: AppTexts.songsSubtitle,
                      ),
                    )
                        .animate()
                        .fadeIn(
                            duration: AppMotion.base, curve: AppMotion.curve)
                        .slideY(
                            begin: 0.03,
                            end: 0,
                            duration: AppMotion.base,
                            curve: AppMotion.curve),
                  ),
                ),
              ),
              for (var i = 0; i < sections.length; i++)
                SliverToBoxAdapter(
                  child: PageColumn(
                    maxWidth: 560,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 36),
                      child: SongSectionReveal(
                        title: sections[i].title,
                        subtitle: sections[i].subtitle,
                        songs: sections[i].songs,
                        index: i,
                      ),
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
