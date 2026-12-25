import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The opening animation, over the app while it loads. It starts from the exact picture Android's
/// launch screen shows (res/drawable/splash_mark.xml: same size, same place, same colours), so the
/// hand-over is seamless: the green arc sweeps once round the ring while the dot pulses, the mark
/// rises a little as "Ajiriwa" appears, then the whole thing fades into the app. Plays once per
/// launch; with "remove animations" on it only fades.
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

  late final AnimationController _play = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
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
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: Listenable.merge([_play, _fade]),
        builder: (context, _) {
          final t = _play.value;
          // Phases of the 1.5 s: the arc sweeps (0.07-0.55), the mark rises and the word appears
          // (0.45-0.8), then it holds.
          final sweep = Curves.easeInOutCubic.transform(_interval(t, 0.07, 0.55));
          final pulse = math.sin(math.pi * _interval(t, 0.2, 0.55));
          final rise = Curves.easeOutCubic.transform(_interval(t, 0.45, 0.8));
          return Opacity(
            opacity: 1 - _fade.value,
            child: ColoredBox(
              color: dark ? _darkBackground : _lightBackground,
              child: Center(
                child: Transform.translate(
                  offset: Offset(0, -34 * rise),
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: [
                      // 288 x 288: the Android 12 launch icon's size.
                      Transform.scale(
                        scale: 1 - 0.14 * rise,
                        child: CustomPaint(
                          size: const Size.square(288),
                          painter: _MarkPainter(dark: dark, arcTurn: sweep, dotScale: 1 + 0.1 * pulse),
                        ),
                      ),
                      Positioned(
                        top: 288 - 38 + 22 * (1 - rise),
                        child: Opacity(
                          opacity: rise,
                          child: Text(
                            'Ajiriwa',
                            // The app's font: the overlay sits above the app's text styling.
                            style: (Theme.of(context).textTheme.headlineMedium ?? const TextStyle()).copyWith(
                              fontSize: 34,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                              color: dark ? const Color(0xFFE6EAE8) : const Color(0xFF1F2937),
                              decoration: TextDecoration.none,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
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

  /// 0..1: how far the green arc has travelled round the ring (one full turn ends where it began).
  final double arcTurn;
  final double dotScale;

  _MarkPainter({required this.dark, required this.arcTurn, required this.dotScale});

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
    // The arc spans -45..45 degrees at rest.
    final start = -math.pi / 4 + 2 * math.pi * arcTurn;
    canvas.drawArc(Rect.fromCircle(center: c, radius: 352.5 * s), start, math.pi / 2, false, stroke..color = green);
    canvas.drawCircle(c, 174 * s * dotScale, Paint()..color = green);
  }

  @override
  bool shouldRepaint(_MarkPainter old) => old.arcTurn != arcTurn || old.dotScale != dotScale || old.dark != dark;
}
