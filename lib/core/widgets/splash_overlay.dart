import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The opening animation, over the app while it loads. It starts from the exact picture Android's
/// launch screen shows (res/drawable/splash_mark.xml: same size, same place, same colours), so the
/// hand-over is seamless. Then: the mark turns once; it shrinks and glides left while "Ajiriwa.net"
/// is written out beside it, green smoke drifting off the letters; the small-logo + name lockup
/// holds a moment and fades into the app. Plays once per launch; with "remove animations" it only
/// fades.
class SplashOverlay extends StatefulWidget {
  const SplashOverlay({super.key});

  /// Played already in this run of the app (a theme or language change rebuilds the tree).
  static bool _played = false;

  @override
  State<SplashOverlay> createState() => _SplashOverlayState();
}

class _SplashOverlayState extends State<SplashOverlay> with TickerProviderStateMixin {
  static const _lightBackground = Color(0xFFF7F8FA);
  static const _darkBackground = Color(0xFF0E1311);
  static const _green = Color(0xFF10B981);

  /// The mark on its 288 dp launch canvas: the ring is 184 dp across (736 of 1152 units).
  static const _canvas = 288.0;
  static const _ring = 184.0;

  /// The mark's size in the final lockup, as a share of the launch size.
  static const _finalScale = 0.36;
  static const _gap = 14.0;

  late final AnimationController _play = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200));
  late final AnimationController _fade = AnimationController(vsync: this, duration: const Duration(milliseconds: 350));
  bool _done = SplashOverlay._played;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_done || _started) return;
    _started = true;
    SplashOverlay._played = true;
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    (still ? Future<void>.delayed(const Duration(milliseconds: 300)) : _play.forward())
        .then((_) => mounted ? _fade.forward() : null)
        .then((_) {
      if (mounted) setState(() => _done = true);
    });
  }

  @override
  void dispose() {
    _play.dispose();
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_done) return const SizedBox.shrink();
    // The phone's light/dark setting, as Android's launch screen uses (not the app's own choice),
    // so the hand-over from it never changes colour.
    final dark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    final ink = dark ? const Color(0xFFE6EAE8) : const Color(0xFF1F2937);
    final style = (Theme.of(context).textTheme.headlineMedium ?? const TextStyle()).copyWith(
      fontSize: 34,
      fontWeight: FontWeight.w800,
      letterSpacing: 0.3,
      height: 1.0,
      color: ink,
      decoration: TextDecoration.none,
    );
    final name = TextSpan(style: style, children: const [
      TextSpan(text: 'Ajiriwa'),
      TextSpan(text: '.net', style: TextStyle(color: _green)),
    ]);
    final measure = TextPainter(text: name, textDirection: TextDirection.ltr)..layout();
    final textW = measure.width;
    final textH = measure.height;

    // The final lockup, centred as one: [small mark][gap][Ajiriwa.net].
    final markW = _ring * _finalScale;
    final groupW = markW + _gap + textW;
    final markEndX = -groupW / 2 + markW / 2;
    final textCenterX = -groupW / 2 + markW + _gap + textW / 2;

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: Listenable.merge([_play, _fade]),
        builder: (context, _) {
          final t = _play.value;
          // 0.04-0.40 the mark turns once; 0.40-0.62 it shrinks and moves left; 0.50-0.80 the name
          // is written out (smoke from 0.48); then it holds.
          final turn = Curves.easeInOutCubic.transform(_interval(t, 0.04, 0.40));
          final move = Curves.easeInOutCubic.transform(_interval(t, 0.40, 0.62));
          final reveal = Curves.easeOutCubic.transform(_interval(t, 0.50, 0.80));

          return Opacity(
            opacity: 1 - _fade.value,
            child: ColoredBox(
              color: dark ? _darkBackground : _lightBackground,
              child: Center(
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    // Smoke behind the letters, rising off them as they are written.
                    Transform.translate(
                      offset: Offset(textCenterX, 0),
                      child: CustomPaint(
                        size: Size(textW + 80, textH + 120),
                        painter: _SmokePainter(t: t, textWidth: textW, textHeight: textH, dark: dark),
                      ),
                    ),
                    // The mark: turns, then shrinks into the lockup.
                    Transform.translate(
                      offset: Offset(markEndX * move, 0),
                      child: Transform.scale(
                        scale: 1 - (1 - _finalScale) * move,
                        child: Transform.rotate(
                          angle: 2 * math.pi * turn,
                          child: CustomPaint(size: const Size.square(_canvas), painter: _MarkPainter(dark: dark)),
                        ),
                      ),
                    ),
                    // "Ajiriwa.net", written out left to right with a soft edge.
                    Transform.translate(
                      offset: Offset(textCenterX, 0),
                      child: ShaderMask(
                        blendMode: BlendMode.dstIn,
                        shaderCallback: (rect) => LinearGradient(
                          colors: const [Colors.white, Colors.white, Colors.transparent],
                          stops: [0, (reveal * 1.15 - 0.15).clamp(0.0, 1.0), (reveal * 1.15).clamp(0.0, 1.0)],
                        ).createShader(rect),
                        child: Text.rich(name, textDirection: TextDirection.ltr),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  static double _interval(double t, double begin, double end) => ((t - begin) / (end - begin)).clamp(0.0, 1.0);
}

/// The mark, drawn as in splash_mark.xml (1152 units across 288 dp).
class _MarkPainter extends CustomPainter {
  final bool dark;

  _MarkPainter({required this.dark});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 1152;
    final c = Offset(size.width / 2, size.height / 2);
    const green = Color(0xFF10B981);

    canvas.drawCircle(c, 337 * s, Paint()..color = dark ? const Color(0xFF18211E) : const Color(0xFFFAFCFB));
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 31 * s;
    canvas.drawCircle(c, 352.5 * s, stroke..color = dark ? const Color(0xFF34403B) : const Color(0xFFD6D6D6));
    // The arc spans -45..45 degrees (it turns with the whole mark).
    canvas.drawArc(Rect.fromCircle(center: c, radius: 352.5 * s), -math.pi / 4, math.pi / 2, false, stroke..color = green);
    canvas.drawCircle(c, 174 * s, Paint()..color = green);
  }

  @override
  bool shouldRepaint(_MarkPainter old) => old.dark != dark;
}

/// Soft green wisps that rise off each letter as the writing passes it, drift and fade. Each wisp
/// is born the moment the reveal reaches its spot on the word, so the smoke follows the pen.
class _SmokePainter extends CustomPainter {
  /// Position in the whole animation (0..1); the writing runs 0.50-0.80 with an ease-out.
  final double t;
  final double textWidth;
  final double textHeight;
  final bool dark;

  _SmokePainter({required this.t, required this.textWidth, required this.textHeight, required this.dark});

  static const _slots = 22; // spots along the word
  static const _perSlot = 3; // wisps per spot

  /// When (in t) the ease-out reveal reaches [along] of the word.
  static double _bornAt(double along) => 0.50 + 0.30 * (1 - math.pow(1 - along, 1 / 3).toDouble());

  @override
  void paint(Canvas canvas, Size size) {
    if (t < 0.5) return;
    final left = (size.width - textWidth) / 2;
    final top = (size.height - textHeight) / 2;
    final rnd = math.Random(7); // the same smoke every time
    for (var i = 0; i < _slots * _perSlot; i++) {
      // All random draws first, so every wisp keeps its own values whatever is skipped.
      final along = ((i ~/ _perSlot) + rnd.nextDouble()) / _slots;
      final life = 0.16 + rnd.nextDouble() * 0.16; // 0.35-0.7 s
      final drift = (rnd.nextDouble() - 0.5) * 46;
      final rise = 18 + rnd.nextDouble() * 52;
      final startY = top + textHeight * (0.15 + rnd.nextDouble() * 0.8);
      final r0 = 3 + rnd.nextDouble() * 5;
      final grow = 10 + rnd.nextDouble() * 14;
      final tone = switch (rnd.nextInt(3)) { 0 => const Color(0xFF10B981), 1 => const Color(0xFF34D399), _ => const Color(0xFF059669) };

      final age = (t - _bornAt(along)) / life;
      if (age <= 0 || age >= 1) continue;
      final eased = Curves.easeOut.transform(age);
      final x = left + along * textWidth + drift * eased;
      final y = startY - rise * eased;
      final r = r0 + grow * eased;
      // In fast, out slow; a little denser on dark backgrounds where green reads softer.
      final alpha = (age < 0.15 ? age / 0.15 : 1 - (age - 0.15) / 0.85) * (dark ? 0.36 : 0.28);
      canvas.drawCircle(
        Offset(x, y),
        r,
        Paint()
          ..color = tone.withValues(alpha: alpha.clamp(0.0, 1.0))
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.75),
      );
    }
  }

  @override
  bool shouldRepaint(_SmokePainter old) => old.t != t || old.dark != dark;
}
