import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../constants.dart';
import '../theme/app_motion.dart';
import '../theme/app_spacing.dart';
import '../widgets/cassette_tape.dart';
import '../widgets/section_title.dart';
import '../widgets/song_list_reveal.dart';
import '../widgets/tag_signature.dart';
import '../widgets/wall_background.dart';
import '../widgets/wall_heading.dart';

class _SongSection {
  final String title;
  final String subtitle;
  final List<SongLink> songs;

  /// The rest of the section, shown by title in a fold-out list.
  final List<SongLink> more;

  const _SongSection(this.title, this.subtitle, this.songs,
      [this.more = const []]);
}

/// Her songs as cassettes taped to the wall, in sections. A section with
/// no songs yet is not shown.
class PlaylistsScreen extends StatelessWidget {
  const PlaylistsScreen({super.key});

  static const _sections = [
    _SongSection(AppTexts.memorySongsTitle, AppTexts.memorySongsSubtitle,
        AppTexts.memorySongs, AppTexts.memorySongsMore),
    _SongSection(AppTexts.danceSongsTitle, AppTexts.danceSongsSubtitle,
        AppTexts.danceSongs),
  ];

  @override
  Widget build(BuildContext context) {
    final sections = _sections
        .where((s) => s.songs.isNotEmpty || s.more.isNotEmpty)
        .toList();
    var order = 0;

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
              for (final section in sections)
                SliverToBoxAdapter(
                  child: PageColumn(
                    maxWidth: 560,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          WallHeading(
                              title: section.title,
                              subtitle: section.subtitle),
                          const SizedBox(height: 28),
                          for (var i = 0; i < section.songs.length; i++)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 30),
                              child: Align(
                                alignment: i.isEven
                                    ? Alignment.centerLeft
                                    : Alignment.centerRight,
                                child: FractionallySizedBox(
                                  widthFactor: 0.9,
                                  child: CassetteTape(
                                    song: section.songs[i],
                                    index: order++,
                                  ),
                                ),
                              ),
                            ),
                          if (section.more.isNotEmpty)
                            Padding(
                              padding:
                                  const EdgeInsets.only(top: 6, bottom: 24),
                              child: SongListReveal(songs: section.more),
                            ),
                        ],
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
