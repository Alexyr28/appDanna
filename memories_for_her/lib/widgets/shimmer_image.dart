import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../constants.dart';
import '../theme/app_motion.dart';

/// Image with a shimmering placeholder shown while the asset frame loads.
/// Tapping it opens the photo full-screen (pinch to zoom, tap to close).
class ShimmerImage extends StatefulWidget {
  final String imageUrl;
  final double borderRadius;
  final double aspectRatio;

  /// Defaults to [imageUrl]; pass a distinct tag when the same photo can be
  /// on screen twice.
  final Object? heroTag;

  const ShimmerImage({
    super.key,
    required this.imageUrl,
    this.borderRadius = 14,
    this.aspectRatio = 3 / 4,
    this.heroTag,
  });

  @override
  State<ShimmerImage> createState() => _ShimmerImageState();
}

class _ShimmerImageState extends State<ShimmerImage> {
  bool _imageLoaded = false;

  void _markLoaded() {
    if (_imageLoaded) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _imageLoaded = true);
    });
  }

  void _openFullScreen() => FullScreenPhoto.open(
      context, widget.imageUrl,
      heroTag: widget.heroTag);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _openFullScreen,
      child: Hero(
        tag: widget.heroTag ?? widget.imageUrl,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          // The photo keeps its natural proportions (portrait and landscape
          // memories both show whole); the shimmer reserves a portrait slot
          // only until the first frame arrives.
          child: Image.asset(
            widget.imageUrl,
            width: double.infinity,
            fit: BoxFit.cover,
            frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
              if (wasSynchronouslyLoaded || frame != null) {
                _markLoaded();
                return AnimatedOpacity(
                  opacity: _imageLoaded || wasSynchronouslyLoaded ? 1 : 0,
                  duration: AppMotion.base,
                  child: child,
                );
              }
              return AspectRatio(
                aspectRatio: widget.aspectRatio,
                child: Container(color: AppColors.cream)
                    .animate(onPlay: (controller) => controller.repeat())
                    .shimmer(
                      duration: AppMotion.slow * 3,
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
              );
            },
            errorBuilder: (context, error, stackTrace) {
              return AspectRatio(
                aspectRatio: widget.aspectRatio,
                child: Container(
                  color: AppColors.cream,
                  child: const Center(
                    child: Icon(Icons.broken_image_outlined,
                        color: AppColors.secondaryText, size: 36),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Black full-screen photo viewer (pinch to zoom, tap or ✕ to close).
/// Pairs with a `Hero(tag: imageUrl)` on the source widget.
class FullScreenPhoto extends StatelessWidget {
  final String imageUrl;
  final Object? heroTag;

  const FullScreenPhoto({super.key, required this.imageUrl, this.heroTag});

  /// [heroTag] defaults to [imageUrl]; pass a distinct one when the same
  /// photo can appear in two places.
  static Future<void> open(BuildContext context, String imageUrl,
      {Object? heroTag}) {
    return Navigator.of(context).push(
      PageRouteBuilder<void>(
        opaque: false,
        barrierColor: Colors.black,
        transitionDuration: AppMotion.base,
        reverseTransitionDuration: AppMotion.base,
        pageBuilder: (_, __, ___) =>
            FullScreenPhoto(imageUrl: imageUrl, heroTag: heroTag),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: () => Navigator.of(context).pop(),
        child: Stack(
          children: [
            Center(
              child: Hero(
                tag: heroTag ?? imageUrl,
                child: InteractiveViewer(
                  maxScale: 4,
                  child: Image.asset(imageUrl, fit: BoxFit.contain),
                ),
              ),
            ),
            SafeArea(
              child: Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Material(
                    color: Colors.white.withValues(alpha: 0.18),
                    shape: const CircleBorder(),
                    child: IconButton(
                      tooltip: 'Cerrar',
                      icon: const Icon(Icons.close_rounded, color: Colors.white),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
