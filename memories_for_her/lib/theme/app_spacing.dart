import 'package:flutter/widgets.dart';

/// Shared layout metrics so every screen breathes the same way on phones
/// and centers into a readable column on wide screens.
class AppSpacing {
  AppSpacing._();

  static const double cardRadius = 20;
  static const double maxContentWidth = 640;

  /// Extra bottom room so content can scroll clear of the translucent
  /// nav bar (Scaffold uses `extendBody: true`).
  static const double navBarClearance = 96;

  /// Horizontal page margin: tighter on narrow phones.
  static double gutter(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 380 ? 16 : 20;
}

/// Centers [child] into a column no wider than [AppSpacing.maxContentWidth]
/// with responsive side gutters.
class PageColumn extends StatelessWidget {
  final Widget child;
  final double maxWidth;

  const PageColumn({
    super.key,
    required this.child,
    this.maxWidth = AppSpacing.maxContentWidth,
  });

  @override
  Widget build(BuildContext context) {
    final g = AppSpacing.gutter(context);
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth + g * 2),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: g),
          child: child,
        ),
      ),
    );
  }
}
