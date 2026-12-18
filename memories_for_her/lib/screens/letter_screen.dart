import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../constants.dart';
import '../theme/app_motion.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import '../widgets/graffiti_accents.dart';
import '../widgets/tag_signature.dart';
import '../widgets/wall_background.dart';

/// Unlock state lives outside the widget: MainScreen rebuilds screens on
/// every tab switch, but the letter should stay open until the app reloads.
final ValueNotifier<bool> _unlocked = ValueNotifier<bool>(false);

/// The letter, written on a street wall, behind a sentimental password.
class LetterScreen extends StatelessWidget {
  const LetterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: WallBackground()),
        SafeArea(
          bottom: false,
          child: ValueListenableBuilder<bool>(
            valueListenable: _unlocked,
            builder: (context, open, _) => AnimatedSwitcher(
              duration: AppMotion.slow,
              switchInCurve: AppMotion.curve,
              switchOutCurve: AppMotion.curveOut,
              child: open
                  ? const _WallLetter(key: ValueKey('letter'))
                  : const _LockedLetter(key: ValueKey('lock')),
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Locked
// ---------------------------------------------------------------------------

class _LockedLetter extends StatefulWidget {
  const _LockedLetter({super.key});

  @override
  State<_LockedLetter> createState() => _LockedLetterState();
}

class _LockedLetterState extends State<_LockedLetter> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  bool _obscure = true;
  bool _error = false;
  int _shakes = 0;
  bool _opening = false;

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  static String _normalize(String s) =>
      s.replaceAll(RegExp(r'\s+'), '').toLowerCase();

  Future<void> _submit() async {
    if (_opening) return;
    if (_normalize(_controller.text) == _normalize(AppTexts.letterPassword)) {
      HapticFeedback.mediumImpact();
      _focus.unfocus();
      final reduce = MediaQuery.disableAnimationsOf(context);
      setState(() {
        _error = false;
        _opening = true;
      });
      await Future<void>.delayed(reduce ? Duration.zero : AppMotion.slow);
      _unlocked.value = true;
    } else {
      HapticFeedback.heavyImpact();
      setState(() {
        _error = true;
        _shakes++;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 380;
    return Center(
      child: SingleChildScrollView(
        padding:
            const EdgeInsets.only(top: 24, bottom: AppSpacing.navBarClearance),
        child: PageColumn(
          maxWidth: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 64,
                height: 64,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    const Positioned(
                      left: -38,
                      top: -38,
                      child: SpraySplatter(size: 140, seed: 11),
                    ),
                    AnimatedContainer(
                      duration: AppMotion.base,
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: _opening
                            ? AppColors.brightBlue
                            : AppColors.deepBlue,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.deepBlue.withValues(alpha: 0.25),
                            blurRadius: 14,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: AnimatedSwitcher(
                        duration: AppMotion.base,
                        child: Icon(
                          _opening
                              ? Icons.lock_open_rounded
                              : Icons.lock_rounded,
                          key: ValueKey(_opening),
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                    ),
                  ],
                ),
              )
                  .animate()
                  .fadeIn(duration: AppMotion.base, curve: AppMotion.curve)
                  .scaleXY(
                      begin: 0.85,
                      end: 1,
                      duration: AppMotion.slow,
                      curve: Curves.easeOutBack),
              const SizedBox(height: 22),
              Text(
                AppTexts.letterTitle,
                textAlign: TextAlign.center,
                style:
                    AppTheme.graffitiFont.copyWith(fontSize: narrow ? 30 : 34),
              ),
              const SizedBox(height: 2),
              const BrushUnderline(width: 140),
              const SizedBox(height: 12),
              Text(
                AppTexts.letterLockHint,
                textAlign: TextAlign.center,
                style: AppTheme.caption.copyWith(fontSize: 14),
              ),
              const SizedBox(height: 24),
              _PasswordField(
                controller: _controller,
                focusNode: _focus,
                obscure: _obscure,
                error: _error,
                onToggle: () => setState(() => _obscure = !_obscure),
                onSubmit: _submit,
                onChanged: () {
                  if (_error) setState(() => _error = false);
                },
              )
                  .animate(key: ValueKey(_shakes), autoPlay: _shakes > 0)
                  .shake(
                      hz: 5,
                      offset: const Offset(8, 0),
                      duration: AppMotion.slow),
              AnimatedSize(
                duration: AppMotion.base,
                curve: AppMotion.curve,
                child: _error
                    ? Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Text(
                          AppTexts.letterLockError,
                          textAlign: TextAlign.center,
                          style: AppTheme.caption.copyWith(
                            fontSize: 14,
                            color: AppColors.accentBlue,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    : const SizedBox(width: double.infinity),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  onPressed: _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.accentBlue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    textStyle: AppTheme.body
                        .copyWith(fontSize: 17, fontWeight: FontWeight.w600),
                  ),
                  child: const Text(AppTexts.letterLockButton),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PasswordField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool obscure;
  final bool error;
  final VoidCallback onToggle;
  final VoidCallback onSubmit;
  final VoidCallback onChanged;

  const _PasswordField({
    required this.controller,
    required this.focusNode,
    required this.obscure,
    required this.error,
    required this.onToggle,
    required this.onSubmit,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color c, double w) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: c, width: w),
        );
    return TextField(
      controller: controller,
      focusNode: focusNode,
      obscureText: obscure,
      autocorrect: false,
      enableSuggestions: false,
      textInputAction: TextInputAction.go,
      onSubmitted: (_) => onSubmit(),
      onChanged: (_) => onChanged(),
      style: AppTheme.body,
      decoration: InputDecoration(
        hintText: AppTexts.letterLockPlaceholder,
        hintStyle: AppTheme.body.copyWith(color: AppColors.secondaryText),
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        prefixIcon: const Icon(Icons.key_rounded, color: AppColors.lightBlue),
        suffixIcon: IconButton(
          tooltip: obscure ? 'Mostrar' : 'Ocultar',
          onPressed: onToggle,
          icon: Icon(
            obscure ? Icons.visibility_rounded : Icons.visibility_off_rounded,
            color: AppColors.secondaryText,
          ),
        ),
        enabledBorder: border(
            error ? AppColors.brightBlue : AppColors.separator,
            error ? 1.5 : 1),
        focusedBorder: border(AppColors.accentBlue, 1.5),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Unlocked: the letter written on the wall
// ---------------------------------------------------------------------------

class _WallLetter extends StatelessWidget {
  const _WallLetter({super.key});

  static const _highlight = 'lo bueno nunca se olvida';

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 380;
    final baseSize = narrow ? 20.0 : 22.0;
    final hand = AppTheme.handFont.copyWith(fontSize: baseSize);
    final paragraphs = AppTexts.letterContent
        .trim()
        .split(RegExp(r'\n\s*\n'))
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList();

    final children = <Widget>[];
    for (var i = 0; i < paragraphs.length; i++) {
      final text = paragraphs[i];
      final tilt = (i.isEven ? -0.6 : 0.6) * math.pi / 180;
      final isHighlight = text.toLowerCase().contains(_highlight);
      final isSignOff = text.startsWith('Con todo mi cariño');

      Widget p = Text(
        text,
        textAlign: isSignOff ? TextAlign.right : TextAlign.left,
        style: isHighlight
            ? hand.copyWith(fontSize: baseSize + 4, fontWeight: FontWeight.w700)
            : hand,
      );
      if (isHighlight) {
        p = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [p, const BrushUnderline(width: 180, thickness: 6)],
        );
      }
      children.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: Align(
            alignment:
                isSignOff ? Alignment.centerRight : Alignment.centerLeft,
            child: Transform.rotate(angle: tilt, child: p),
          ),
        )
            .animate(delay: AppMotion.staggerStep * math.min(i + 2, 8))
            .fadeIn(duration: AppMotion.slow, curve: AppMotion.curve),
      );
      // A sprayed heart between some paragraphs, like a pause on the wall.
      if (i == 1 || i == 4) {
        children.add(const Padding(
          padding: EdgeInsets.only(bottom: 14),
          child: Center(child: _SprayHeart()),
        ));
      }
    }

    return SingleChildScrollView(
      padding:
          const EdgeInsets.only(top: 28, bottom: AppSpacing.navBarClearance),
      child: PageColumn(
        maxWidth: 600,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 36,
                  height: 36,
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: [
                      const Positioned(
                        left: -27,
                        top: -27,
                        child: SpraySplatter(size: 90, seed: 3),
                      ),
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppColors.brightBlue.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.lock_open_rounded,
                            color: AppColors.brightBlue, size: 20),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  AppTexts.letterTitle,
                  style: AppTheme.graffitiFont
                      .copyWith(fontSize: narrow ? 30 : 34),
                ),
                const SizedBox(height: 2),
                const BrushUnderline(width: 140),
              ],
            )
                .animate()
                .fadeIn(duration: AppMotion.base, curve: AppMotion.curve)
                .slideY(
                    begin: 0.03,
                    end: 0,
                    duration: AppMotion.base,
                    curve: AppMotion.curve),
            const SizedBox(height: 28),
            ...children,
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: Transform.rotate(
                angle: -3 * math.pi / 180,
                child: Text(
                  AppTexts.letterSignature,
                  style: AppTheme.graffitiFont.copyWith(
                    fontSize: 26,
                    color: AppColors.accentBlue,
                  ),
                ),
              ),
            )
                .animate(delay: AppMotion.staggerStep * 9)
                .fadeIn(duration: AppMotion.slow, curve: AppMotion.curve),
            const TagSignature(),
          ],
        ),
      ),
    );
  }
}

/// A small blue heart sprayed on the wall, with dust around it.
class _SprayHeart extends StatelessWidget {
  const _SprayHeart();

  @override
  Widget build(BuildContext context) {
    return const ExcludeSemantics(
      child: SizedBox(
        width: 60,
        height: 44,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Positioned(
                left: -6, top: -14, child: SpraySplatter(size: 72, seed: 19)),
            Icon(Icons.favorite_rounded,
                color: AppColors.brightBlue, size: 24),
          ],
        ),
      ),
    );
  }
}
