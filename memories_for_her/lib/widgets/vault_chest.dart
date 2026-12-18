import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../constants.dart';
import '../theme/app_motion.dart';
import '../theme/app_theme.dart';
import 'graffiti_accents.dart';
import 'paste_up_photo.dart';
import 'tag_signature.dart';

/// "El baúl": a closed blue chest that opens on tap (the lid swings back in
/// 3D) and reveals the saved memories as pasted-up photos.
class VaultChest extends StatefulWidget {
  final List<TimelineItem> items;

  const VaultChest({super.key, required this.items});

  @override
  State<VaultChest> createState() => _VaultChestState();
}

class _VaultChestState extends State<VaultChest>
    with SingleTickerProviderStateMixin {
  late final AnimationController _lid = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );
  final _chestKey = GlobalKey();
  bool _open = false;

  @override
  void dispose() {
    _lid.dispose();
    super.dispose();
  }

  void _toggle() {
    HapticFeedback.mediumImpact();
    final reduce = MediaQuery.disableAnimationsOf(context);
    setState(() => _open = !_open);
    if (_open) {
      reduce ? _lid.value = 1 : _lid.forward();
    } else {
      reduce ? _lid.value = 0 : _lid.reverse();
      // Bring the chest back into view after the memories collapse.
      final ctx = _chestKey.currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(ctx,
            duration: reduce ? Duration.zero : AppMotion.slow,
            curve: AppMotion.curve,
            alignment: 0.2);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          label: _open ? AppTexts.vaultClose : 'Abrir el baúl',
          child: GestureDetector(
            key: _chestKey,
            behavior: HitTestBehavior.opaque,
            onTap: _toggle,
            child: Column(
              children: [
                Text(
                  AppTexts.vaultSubtitle,
                  textAlign: TextAlign.center,
                  style: AppTheme.scriptFont.copyWith(
                    fontSize: 26,
                    color: AppColors.brightBlue,
                  ),
                ),
                const SizedBox(height: 18),
                _Chest(lid: _lid),
                const SizedBox(height: 12),
                AnimatedSwitcher(
                  duration: AppMotion.base,
                  child: Text(
                    _open ? '💙' : AppTexts.vaultHint,
                    key: ValueKey(_open),
                    style: AppTheme.caption.copyWith(
                      fontSize: 13,
                      color: AppColors.secondaryText,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        AnimatedSize(
          duration: reduce ? Duration.zero : AppMotion.slow,
          curve: AppMotion.curve,
          alignment: Alignment.topCenter,
          child: _open
              ? _Contents(items: widget.items, onClose: _toggle)
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

/// The drawn chest: a domed lid hinged at the back and a body with straps
/// and a lock plate. [lid] drives the opening (0 closed → 1 open).
class _Chest extends StatelessWidget {
  final Animation<double> lid;

  const _Chest({required this.lid});

  static const _width = 220.0;
  static const _lidHeight = 52.0;
  static const _bodyHeight = 104.0;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: lid,
        builder: (context, _) {
          // Seen from the front and a bit above: the lid tips back (its
          // outside foreshortens to a sliver), then its lining shows above
          // the hinge. A small overshoot at the end makes it settle.
          final p = Curves.easeInOut.transform(lid.value);
          final showInside = p > 0.5;
          final scaleY = showInside
              ? 0.12 + Curves.easeOutBack.transform((p - 0.5) * 2) * 0.58
              : 1 - p * 2 * 0.88;
          final glow = Curves.easeOut.transform(lid.value);
          return SizedBox(
            width: _width + 40,
            height: _lidHeight + _bodyHeight + 30,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.bottomCenter,
              children: [
                // Light spilling out of the open chest.
                Positioned(
                  bottom: _bodyHeight - 30,
                  child: Opacity(
                    opacity: glow,
                    child: Container(
                      width: _width + 30,
                      height: 90,
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          colors: [
                            AppColors.skyBlue.withValues(alpha: 0.9),
                            AppColors.iceBlue.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const Positioned(bottom: 0, child: _Body()),
                // Lid, hinged on its bottom edge.
                Positioned(
                  bottom: _bodyHeight - 2,
                  child: Transform(
                    alignment: Alignment.bottomCenter,
                    transform: Matrix4.diagonal3Values(1, scaleY, 1),
                    child: _Lid(showInside: showInside),
                  ),
                ),
                // Lock plate sits over the seam.
                Positioned(
                  bottom: _bodyHeight - 22,
                  child: Container(
                    width: 34,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.lightBlue,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.iceBlue, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.deepBlue.withValues(alpha: 0.3),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(
                      lid.value > 0.15
                          ? Icons.lock_open_rounded
                          : Icons.lock_rounded,
                      size: 18,
                      color: AppColors.deepBlue,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Lid extends StatelessWidget {
  final bool showInside;

  const _Lid({required this.showInside});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _Chest._width + 8,
      height: _Chest._lidHeight,
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: showInside
              ? const [AppColors.softBlue, AppColors.accentBlue]
              : const [Color(0xFF2A5283), AppColors.deepBlue],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepBlue.withValues(alpha: 0.25),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: CustomPaint(painter: _StrapsPainter(grain: !showInside)),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _Chest._width,
      height: _Chest._bodyHeight,
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(10)),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF244A78), AppColors.deepBlue],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepBlue.withValues(alpha: 0.3),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          const Positioned.fill(
            child: CustomPaint(painter: _StrapsPainter(grain: true)),
          ),
          // Her tag as a small stencil on the chest front.
          Positioned(
            right: 34,
            bottom: 14,
            child: Opacity(
              opacity: 0.5,
              child: ColorFiltered(
                colorFilter: const ColorFilter.mode(
                    AppColors.iceBlue, BlendMode.srcIn),
                child: Image.asset(TagSignature.asset, width: 54),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Wood grain plus two light-blue metal straps.
class _StrapsPainter extends CustomPainter {
  final bool grain;

  const _StrapsPainter({required this.grain});

  @override
  void paint(Canvas canvas, Size size) {
    if (grain) {
      final line = Paint()
        ..color = Colors.white.withValues(alpha: 0.06)
        ..strokeWidth = 1;
      for (var y = 10.0; y < size.height; y += 13) {
        final path = Path()..moveTo(0, y);
        for (var x = 0.0; x <= size.width; x += 20) {
          path.lineTo(x, y + math.sin((x + y) / 23) * 1.6);
        }
        canvas.drawPath(path, line..style = PaintingStyle.stroke);
      }
    }
    final strap = Paint()..color = AppColors.lightBlue.withValues(alpha: 0.85);
    final rivet = Paint()..color = AppColors.iceBlue;
    for (final fx in [0.18, 0.82]) {
      final x = size.width * fx;
      canvas.drawRect(Rect.fromLTWH(x - 7, 0, 14, size.height), strap);
      for (var y = 9.0; y < size.height; y += 22) {
        canvas.drawCircle(Offset(x, y), 2, rivet);
      }
    }
  }

  @override
  bool shouldRepaint(_StrapsPainter old) => old.grain != grain;
}

/// The memories inside the chest, pasted up on an ice-blue lining.
class _Contents extends StatelessWidget {
  final List<TimelineItem> items;
  final VoidCallback onClose;

  const _Contents({required this.items, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.fromLTRB(16, 30, 16, 20),
      decoration: BoxDecoration(
        color: AppColors.iceBlue.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
            color: AppColors.softBlue.withValues(alpha: 0.6), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.only(bottom: 34),
            child: _IntroNote(),
          )
              .animate()
              .fadeIn(duration: AppMotion.slow, curve: AppMotion.curve)
              .slideY(
                  begin: 0.06,
                  end: 0,
                  duration: AppMotion.slow,
                  curve: AppMotion.curve),
          for (var i = 0; i < items.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 34),
              child: Align(
                alignment:
                    i.isEven ? Alignment.centerLeft : Alignment.centerRight,
                child: FractionallySizedBox(
                  widthFactor: 0.9,
                  child: PasteUpPhoto(
                    image: items[i].imageUrl,
                    heroTag: 'baul-$i',
                    rotation: PasteUpPhoto.tiltFor(i + 3) * 0.7,
                    seed: 40 + i,
                    note: _MemoryNote(item: items[i]),
                  ),
                ),
              ),
            )
                .animate(delay: AppMotion.staggerStep * math.min(i, 4))
                .fadeIn(duration: AppMotion.slow, curve: AppMotion.curve)
                .slideY(
                    begin: 0.06,
                    end: 0,
                    duration: AppMotion.slow,
                    curve: AppMotion.curve),
          Center(
            child: TextButton.icon(
              onPressed: onClose,
              icon: const Icon(Icons.lock_rounded, size: 18),
              label: const Text(AppTexts.vaultClose),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.accentBlue,
                textStyle: AppTheme.body
                    .copyWith(fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Opening note inside the chest: why these photos matter.
class _IntroNote extends StatelessWidget {
  const _IntroNote();

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -1.2 * math.pi / 180,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(6),
          boxShadow: [
            BoxShadow(
              color: AppColors.deepBlue.withValues(alpha: 0.12),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              AppTexts.vaultIntroTitle,
              textAlign: TextAlign.center,
              style: AppTheme.scriptFont.copyWith(
                fontSize: 28,
                color: AppColors.brightBlue,
              ),
            ),
            const SizedBox(height: 2),
            const BrushUnderline(width: 84, thickness: 5),
            const SizedBox(height: 12),
            Text(
              AppTexts.vaultIntro,
              textAlign: TextAlign.center,
              style: AppTheme.body.copyWith(
                fontSize: 15,
                height: 1.5,
                color: AppColors.deepBlue,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MemoryNote extends StatelessWidget {
  final TimelineItem item;

  const _MemoryNote({required this.item});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          item.date.toUpperCase(),
          style: AppTheme.caption.copyWith(
            fontSize: 11,
            letterSpacing: 0.8,
            fontWeight: FontWeight.w600,
            color: AppColors.brightBlue,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          item.title,
          style: AppTheme.headingFont.copyWith(
            fontSize: 17,
            color: AppColors.darkText,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          item.description,
          style: AppTheme.body.copyWith(
            fontSize: 14,
            height: 1.4,
            color: AppColors.secondaryText,
          ),
        ),
      ],
    );
  }
}
