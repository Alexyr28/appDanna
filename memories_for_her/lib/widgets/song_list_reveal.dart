import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';
import '../constants.dart';
import '../theme/app_motion.dart';
import '../theme/app_theme.dart';
import 'cassette_tape.dart';
import 'paste_up_photo.dart';
import 'wall_heading.dart';

/// One Music section: wall heading, a cassette to tap, and below it the
/// paper list of song titles (each opens the track in Spotify). Starts
/// closed.
class SongSectionReveal extends StatefulWidget {
  final String title;
  final String subtitle;
  final List<SongLink> songs;
  final int index;

  const SongSectionReveal({
    super.key,
    required this.title,
    required this.subtitle,
    required this.songs,
    required this.index,
  });

  @override
  State<SongSectionReveal> createState() => _SongSectionRevealState();
}

class _SongSectionRevealState extends State<SongSectionReveal> {
  final _cassetteKey = GlobalKey();
  bool _open = false;

  void _toggle() {
    final closing = _open;
    setState(() => _open = !_open);
    if (closing) {
      final ctx = _cassetteKey.currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(ctx,
            duration: AppMotion.slow,
            curve: AppMotion.curve,
            alignment: 0.3);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    final caption = '${widget.songs.length} ${AppTexts.songsCountSuffix} · '
        '${_open ? AppTexts.songsTapToClose : AppTexts.songsTapToOpen}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WallHeading(title: widget.title, subtitle: widget.subtitle),
        const SizedBox(height: 26),
        Align(
          alignment:
              widget.index.isEven ? Alignment.centerLeft : Alignment.centerRight,
          child: FractionallySizedBox(
            widthFactor: 0.9,
            child: CassetteTape(
              key: _cassetteKey,
              title: widget.title,
              caption: caption,
              open: _open,
              onTap: _toggle,
              index: widget.index,
            ),
          ),
        ),
        AnimatedSize(
          duration: reduce ? Duration.zero : AppMotion.slow,
          curve: AppMotion.curve,
          alignment: Alignment.topCenter,
          child: _open
              ? Padding(
                  padding: const EdgeInsets.only(top: 30),
                  child: _SongSheet(songs: widget.songs, onClose: () {
                    HapticFeedback.lightImpact();
                    _toggle();
                  }),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

class _SongSheet extends StatelessWidget {
  final List<SongLink> songs;
  final VoidCallback onClose;

  const _SongSheet({required this.songs, required this.onClose});

  Future<void> _launch(String url) async {
    HapticFeedback.selectionClick();
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < songs.length; i++) {
      final song = songs[i];
      if (i > 0) {
        rows.add(const Divider(
            height: 1, thickness: 1, color: AppColors.separator));
      }
      rows.add(
        Semantics(
          button: true,
          label: '${song.title}. Abrir en Spotify',
          excludeSemantics: true,
          child: InkWell(
            onTap: () => _launch(song.spotifyUrl),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
              child: Row(
                children: [
                  SizedBox(
                    width: 34,
                    child: Text(
                      '${i + 1}',
                      style: AppTheme.graffitiFont.copyWith(
                          fontSize: 16, color: AppColors.brightBlue),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      song.title,
                      style: AppTheme.handFont
                          .copyWith(fontSize: 21, height: 1.15),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.play_circle_outline_rounded,
                      color: AppColors.accentBlue, size: 22),
                ],
              ),
            ),
          ),
        )
            .animate(delay: AppMotion.staggerStep * math.min(i, 10))
            .fadeIn(duration: AppMotion.base, curve: AppMotion.curve)
            .slideX(
                begin: 0.04,
                end: 0,
                duration: AppMotion.base,
                curve: AppMotion.curve),
      );
    }

    return Transform.rotate(
      angle: -0.8 * math.pi / 180,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 6),
            decoration: BoxDecoration(
              color: const Color(0xFFFBFCFE),
              borderRadius: BorderRadius.circular(6),
              boxShadow: [
                BoxShadow(
                  color: AppColors.deepBlue.withValues(alpha: 0.14),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Material(
              type: MaterialType.transparency,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ...rows,
                  const SizedBox(height: 6),
                  Center(
                    child: TextButton.icon(
                      onPressed: onClose,
                      icon: const Icon(Icons.expand_less_rounded),
                      label: const Text(AppTexts.songsClose),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.accentBlue,
                        textStyle: AppTheme.body.copyWith(fontSize: 15),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Positioned(top: -9, left: 30, child: TapeStrip(angle: -0.4)),
          const Positioned(
              top: -9, right: 30, child: TapeStrip(angle: 0.4)),
        ],
      ),
    );
  }
}
