import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';
import '../constants.dart';
import '../theme/app_motion.dart';
import '../theme/app_theme.dart';
import 'paste_up_photo.dart';

/// "+N canciones…" taped to the wall; tapping unfolds a paper list with
/// just the song titles, each opening the track in Spotify.
class SongListReveal extends StatefulWidget {
  final List<SongLink> songs;

  const SongListReveal({super.key, required this.songs});

  @override
  State<SongListReveal> createState() => _SongListRevealState();
}

class _SongListRevealState extends State<SongListReveal> {
  final _buttonKey = GlobalKey();
  bool _open = false;

  void _toggle() {
    HapticFeedback.lightImpact();
    final closing = _open;
    setState(() => _open = !_open);
    if (closing) {
      final ctx = _buttonKey.currentContext;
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _OpenButton(
          key: _buttonKey,
          count: widget.songs.length,
          open: _open,
          onTap: _toggle,
        ),
        AnimatedSize(
          duration: reduce ? Duration.zero : AppMotion.slow,
          curve: AppMotion.curve,
          alignment: Alignment.topCenter,
          child: _open
              ? Padding(
                  padding: const EdgeInsets.only(top: 26),
                  child: _SongSheet(songs: widget.songs, onClose: _toggle),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

class _OpenButton extends StatelessWidget {
  final int count;
  final bool open;
  final VoidCallback onTap;

  const _OpenButton({
    super.key,
    required this.count,
    required this.open,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      expanded: open,
      child: Transform.rotate(
        angle: 1.2 * math.pi / 180,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              elevation: 0,
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: AppColors.brightBlue.withValues(alpha: 0.35),
                        width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.deepBlue.withValues(alpha: 0.12),
                        blurRadius: 12,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.queue_music_rounded,
                          color: AppColors.brightBlue, size: 26),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '+$count ${AppTexts.songsMoreSuffix}',
                          style: AppTheme.handFont.copyWith(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              height: 1.15),
                        ),
                      ),
                      AnimatedRotation(
                        turns: open ? 0.5 : 0,
                        duration: AppMotion.base,
                        curve: AppMotion.curve,
                        child: const Icon(Icons.expand_more_rounded,
                            color: AppColors.accentBlue),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const Positioned(
                top: -8, left: 24, child: TapeStrip(angle: -0.35)),
          ],
        ),
      ),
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
                      label: const Text(AppTexts.songsMoreClose),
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
