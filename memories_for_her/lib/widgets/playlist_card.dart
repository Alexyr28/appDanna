import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';
import '../constants.dart';
import '../theme/app_motion.dart';
import '../theme/app_theme.dart';
import 'content_card.dart';

/// Apple Music–style song row: artwork tile, title + note, play button.
/// Presses down softly when touched and opens the track in Spotify.
class PlaylistCard extends StatefulWidget {
  final PlaylistItem playlist;
  final int index;

  const PlaylistCard({super.key, required this.playlist, required this.index});

  @override
  State<PlaylistCard> createState() => _PlaylistCardState();
}

class _PlaylistCardState extends State<PlaylistCard> {
  bool _pressed = false;

  Future<void> _open() async {
    HapticFeedback.lightImpact();
    final uri = Uri.parse(widget.playlist.spotifyUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final playlist = widget.playlist;
    return Semantics(
      button: true,
      label: '${playlist.name}. ${playlist.description}',
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: _open,
        child: AnimatedScale(
          scale: _pressed ? 0.97 : 1,
          duration: AppMotion.fast,
          curve: AppMotion.curve,
          child: ContentCard(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.accentBlue.withValues(alpha: 0.18),
                        AppColors.blush.withValues(alpha: 0.45),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(playlist.emoji,
                        style: const TextStyle(fontSize: 26)),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        playlist.name,
                        style: AppTheme.headingFont.copyWith(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        playlist.description,
                        style: AppTheme.caption.copyWith(fontSize: 14),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.accentBlue.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.play_arrow_rounded,
                    color: AppColors.accentBlue,
                    size: 22,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    )
        .animate(delay: AppMotion.staggerStep * widget.index)
        .fadeIn(duration: AppMotion.base, curve: AppMotion.curve)
        .slideY(begin: 0.04, end: 0, duration: AppMotion.base, curve: AppMotion.curve);
  }
}
