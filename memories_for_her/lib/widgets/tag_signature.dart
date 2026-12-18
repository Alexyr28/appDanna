import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Danna's graffiti tag ("Urqu"), small and faint, slightly tilted — used
/// as a hand-signed mark at the end of each section.
class TagSignature extends StatelessWidget {
  final double width;
  final double opacity;

  static const asset = 'assets/images/tag_urqu.png';

  const TagSignature({super.key, this.width = 96, this.opacity = 0.55});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Transform.rotate(
          angle: -4 * math.pi / 180,
          child: Opacity(
            opacity: opacity,
            child: Image.asset(asset, width: width, semanticLabel: 'Urqu'),
          ),
        ),
      ),
    );
  }
}
