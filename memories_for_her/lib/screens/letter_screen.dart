import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../constants.dart';
import '../letters/letter_crypto.dart';
import '../letters/letter_two.dart';
import '../theme/app_motion.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import '../widgets/graffiti_accents.dart';
import '../widgets/tag_signature.dart';
import '../widgets/wall_background.dart';

/// One letter on the wall: its envelope label, lock hint and how to unlock.
class _LetterDef {
  final String title;
  final String hint;

  /// Paragraph positions counted from the end (1 = last): the one that
  /// gets the brush-stroke highlight and the right-aligned sign-off. By
  /// position, not by phrase, so no words of an encrypted letter end up
  /// in the code.
  final int highlightFromEnd;
  final int closingFromEnd;
  final String? signature;

  /// Returns the letter text, or null when the password is wrong.
  final Future<String?> Function(String password) unlock;

  const _LetterDef({
    required this.title,
    required this.hint,
    required this.highlightFromEnd,
    required this.closingFromEnd,
    required this.unlock,
    this.signature,
  });
}

Future<String?> _unlockFirst(String pw) async =>
    normalizePassword(pw) == normalizePassword(AppTexts.letterPassword)
        ? AppTexts.letterContent
        : null;

/// Newest first. Letter 2 is AES-encrypted with its password (see
/// lib/letters/); letter 1 is a sentimental lock only.
final List<_LetterDef> _letters = [
  _LetterDef(
    title: AppTexts.letterTwoTitle,
    hint: AppTexts.letterTwoHint,
    highlightFromEnd: 3,
    closingFromEnd: 1,
    unlock: (pw) => decryptLetter(letterTwo, pw),
  ),
  const _LetterDef(
    title: AppTexts.letterTitle,
    hint: AppTexts.letterLockHint,
    highlightFromEnd: 3,
    closingFromEnd: 2,
    signature: AppTexts.letterSignature,
    unlock: _unlockFirst,
  ),
];

// In-memory state kept outside the widgets: MainScreen rebuilds screens on
// every tab switch, but opened letters stay open until the app reloads.
final ValueNotifier<int?> _openIndex = ValueNotifier<int?>(null);
final ValueNotifier<int> _unlockTick = ValueNotifier<int>(0);
final Map<int, String> _unlockedText = {};

void _open(int? index) => _openIndex.value = index;

/// The letters, written on a street wall, each behind its own password.
class LetterScreen extends StatelessWidget {
  const LetterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: WallBackground()),
        SafeArea(
          bottom: false,
          child: AnimatedBuilder(
            animation: Listenable.merge([_openIndex, _unlockTick]),
            builder: (context, _) {
              final i = _openIndex.value;
              final Widget child;
              if (i == null) {
                child = const _Envelopes(key: ValueKey('envelopes'));
              } else if (_unlockedText.containsKey(i)) {
                child = _WallLetter(
                  key: ValueKey('letter-$i'),
                  def: _letters[i],
                  text: _unlockedText[i]!,
                );
              } else {
                child = _LockedLetter(key: ValueKey('lock-$i'), index: i);
              }
              return AnimatedSwitcher(
                duration: AppMotion.slow,
                switchInCurve: AppMotion.curve,
                switchOutCurve: AppMotion.curveOut,
                child: child,
              );
            },
          ),
        ),
      ],
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        onPressed: () => _open(null),
        icon: const Icon(Icons.chevron_left_rounded, size: 22),
        label: const Text(AppTexts.lettersBack),
        style: TextButton.styleFrom(
          foregroundColor: AppColors.accentBlue,
          padding: const EdgeInsets.only(left: 0, right: 12),
          textStyle: AppTheme.body.copyWith(fontSize: 16),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Envelopes pasted on the wall
// ---------------------------------------------------------------------------

class _Envelopes extends StatelessWidget {
  const _Envelopes({super.key});

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 380;
    return SingleChildScrollView(
      padding:
          const EdgeInsets.only(top: 28, bottom: AppSpacing.navBarClearance),
      child: PageColumn(
        maxWidth: 520,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppTexts.lettersTitle,
                    style: AppTheme.graffitiFont
                        .copyWith(fontSize: narrow ? 30 : 34)),
                const SizedBox(height: 2),
                const BrushUnderline(width: 130),
                const SizedBox(height: 6),
                Text(
                  AppTexts.lettersSubtitle,
                  style: AppTheme.body.copyWith(
                      fontSize: 17, color: AppColors.secondaryText),
                ),
              ],
            ).animate().fadeIn(duration: AppMotion.base, curve: AppMotion.curve),
            const SizedBox(height: 36),
            for (var i = 0; i < _letters.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 40),
                child: Align(
                  alignment:
                      i.isEven ? Alignment.centerLeft : Alignment.centerRight,
                  child: FractionallySizedBox(
                    widthFactor: 0.9,
                    child: _Envelope(index: i),
                  ),
                ),
              )
                  .animate(delay: AppMotion.staggerStep * (i + 1))
                  .fadeIn(duration: AppMotion.slow, curve: AppMotion.curve)
                  .slideY(
                      begin: 0.05,
                      end: 0,
                      duration: AppMotion.slow,
                      curve: AppMotion.curve),
            const TagSignature(),
          ],
        ),
      ),
    );
  }
}

class _Envelope extends StatefulWidget {
  final int index;

  const _Envelope({required this.index});

  @override
  State<_Envelope> createState() => _EnvelopeState();
}

class _EnvelopeState extends State<_Envelope> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final def = _letters[widget.index];
    final unlocked = _unlockedText.containsKey(widget.index);
    final tilt = (widget.index.isEven ? -2.0 : 1.8) * math.pi / 180;

    return Semantics(
      button: true,
      label: '${def.title}. ${unlocked ? 'Abierta' : 'Con candado'}',
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: () {
          HapticFeedback.lightImpact();
          _open(widget.index);
        },
        child: AnimatedScale(
          scale: _pressed ? 0.97 : 1,
          duration: AppMotion.fast,
          child: Transform.rotate(
            angle: tilt,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                AspectRatio(
                  aspectRatio: 1.6,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.deepBlue.withValues(alpha: 0.16),
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: CustomPaint(
                      painter: _EnvelopePainter(),
                      child: Stack(
                        children: [
                          // Wax seal where the flap meets.
                          Align(
                            alignment: const Alignment(0, -0.02),
                            child: Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: unlocked
                                    ? AppColors.brightBlue
                                    : AppColors.deepBlue,
                                shape: BoxShape.circle,
                                border:
                                    Border.all(color: AppColors.iceBlue, width: 3),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.deepBlue
                                        .withValues(alpha: 0.3),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Icon(
                                unlocked
                                    ? Icons.lock_open_rounded
                                    : Icons.lock_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                          Align(
                            alignment: const Alignment(0, 0.82),
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              child: Text(
                                def.title,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.handFont.copyWith(
                                    fontSize: 26, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const Positioned(top: -9, left: 14, child: _Tape(angle: -0.45)),
                const Positioned(
                    top: -9, right: 14, child: _Tape(angle: 0.4)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Envelope flap lines and a soft spray rim.
class _EnvelopePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = AppColors.lightBlue.withValues(alpha: 0.7)
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;
    final flap = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height * 0.48)
      ..lineTo(size.width, 0);
    canvas.drawPath(
        flap,
        Paint()
          ..color = AppColors.iceBlue.withValues(alpha: 0.55)
          ..style = PaintingStyle.fill);
    canvas.drawPath(flap, line);
    canvas.drawLine(Offset(0, size.height),
        Offset(size.width * 0.36, size.height * 0.62), line);
    canvas.drawLine(Offset(size.width, size.height),
        Offset(size.width * 0.64, size.height * 0.62), line);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          (Offset.zero & size).inflate(3), const Radius.circular(6)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..color = AppColors.brightBlue.withValues(alpha: 0.45)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.2),
    );
  }

  @override
  bool shouldRepaint(_EnvelopePainter oldDelegate) => false;
}

class _Tape extends StatelessWidget {
  final double angle;

  const _Tape({required this.angle});

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      child: Container(
        width: 50,
        height: 17,
        decoration: BoxDecoration(
          color: AppColors.iceBlue.withValues(alpha: 0.75),
          border: Border.symmetric(
            vertical: BorderSide(
                color: Colors.white.withValues(alpha: 0.6), width: 1.5),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Locked
// ---------------------------------------------------------------------------

class _LockedLetter extends StatefulWidget {
  final int index;

  const _LockedLetter({super.key, required this.index});

  @override
  State<_LockedLetter> createState() => _LockedLetterState();
}

class _LockedLetterState extends State<_LockedLetter> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  bool _obscure = true;
  bool _error = false;
  int _shakes = 0;
  bool _busy = false;
  bool _opening = false;

  _LetterDef get _def => _letters[widget.index];

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || _opening) return;
    setState(() => _busy = true);
    final text = await _def.unlock(_controller.text);
    if (!mounted) return;
    if (text != null) {
      HapticFeedback.mediumImpact();
      _focus.unfocus();
      final reduce = MediaQuery.disableAnimationsOf(context);
      setState(() {
        _busy = false;
        _error = false;
        _opening = true;
      });
      await Future<void>.delayed(reduce ? Duration.zero : AppMotion.slow);
      _unlockedText[widget.index] = text;
      _unlockTick.value++;
    } else {
      HapticFeedback.heavyImpact();
      setState(() {
        _busy = false;
        _error = true;
        _shakes++;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 380;
    return SingleChildScrollView(
      padding:
          const EdgeInsets.only(top: 12, bottom: AppSpacing.navBarClearance),
      child: PageColumn(
        maxWidth: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _BackButton(),
            const SizedBox(height: 36),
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
                      color:
                          _opening ? AppColors.brightBlue : AppColors.deepBlue,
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
                        _opening ? Icons.lock_open_rounded : Icons.lock_rounded,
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
              _def.title,
              textAlign: TextAlign.center,
              style: AppTheme.graffitiFont.copyWith(fontSize: narrow ? 30 : 34),
            ),
            const SizedBox(height: 2),
            const BrushUnderline(width: 140),
            const SizedBox(height: 12),
            Text(
              _def.hint,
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
                    hz: 5, offset: const Offset(8, 0), duration: AppMotion.slow),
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
                child: _busy
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2.2, color: Colors.white),
                      )
                    : const Text(AppTexts.letterLockButton),
              ),
            ),
          ],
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
  final _LetterDef def;
  final String text;

  const _WallLetter({super.key, required this.def, required this.text});

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 380;
    final baseSize = narrow ? 20.0 : 22.0;
    final hand = AppTheme.handFont.copyWith(fontSize: baseSize);
    final paragraphs = text
        .trim()
        .split(RegExp(r'\n\s*\n'))
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList();

    final children = <Widget>[];
    for (var i = 0; i < paragraphs.length; i++) {
      final p = paragraphs[i];
      final tilt = (i.isEven ? -0.6 : 0.6) * math.pi / 180;
      final fromEnd = paragraphs.length - i;
      final isHighlight = fromEnd == def.highlightFromEnd;
      final isClosing = fromEnd == def.closingFromEnd;

      Widget w = Text(
        p,
        textAlign: isClosing ? TextAlign.right : TextAlign.left,
        style: isHighlight
            ? hand.copyWith(fontSize: baseSize + 4, fontWeight: FontWeight.w700)
            : hand,
      );
      if (isHighlight) {
        w = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [w, const BrushUnderline(width: 180, thickness: 6)],
        );
      }
      children.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: Align(
            alignment: isClosing ? Alignment.centerRight : Alignment.centerLeft,
            child: Transform.rotate(angle: tilt, child: w),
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
          const EdgeInsets.only(top: 12, bottom: AppSpacing.navBarClearance),
      child: PageColumn(
        maxWidth: 600,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _BackButton(),
            const SizedBox(height: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  def.title,
                  style:
                      AppTheme.graffitiFont.copyWith(fontSize: narrow ? 30 : 34),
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
            if (def.signature != null) ...[
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: Transform.rotate(
                  angle: -3 * math.pi / 180,
                  child: Text(
                    def.signature!,
                    style: AppTheme.graffitiFont.copyWith(
                      fontSize: 26,
                      color: AppColors.accentBlue,
                    ),
                  ),
                ),
              )
                  .animate(delay: AppMotion.staggerStep * 9)
                  .fadeIn(duration: AppMotion.slow, curve: AppMotion.curve),
            ],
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
