import '../../../assistant/presentation/ari_animation.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The "application sent" moment: the circle pops in, the tick draws itself, a ring and a few sparks
/// burst out (with a light haptic tap), then the text and buttons rise in. With the system's "remove
/// animations" setting on, everything shows at once.
class ApplicationSentView extends StatefulWidget {
  final String title;
  final String message;

  /// The buttons under the message.
  final List<Widget> actions;

  const ApplicationSentView({super.key, required this.title, required this.message, required this.actions});

  @override
  State<ApplicationSentView> createState() => _ApplicationSentViewState();
}

class _ApplicationSentViewState extends State<ApplicationSentView> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
  bool _tapped = false;

  // The parts of the moment, in order.
  late final Animation<double> _circle = CurvedAnimation(parent: _c, curve: const Interval(0, 0.35, curve: Curves.elasticOut));
  late final Animation<double> _tick = CurvedAnimation(parent: _c, curve: const Interval(0.25, 0.55, curve: Curves.easeOutCubic));
  late final Animation<double> _burst = CurvedAnimation(parent: _c, curve: const Interval(0.45, 0.85, curve: Curves.easeOut));
  late final Animation<double> _title = CurvedAnimation(parent: _c, curve: const Interval(0.5, 0.75, curve: Curves.easeOutCubic));
  late final Animation<double> _message = CurvedAnimation(parent: _c, curve: const Interval(0.6, 0.85, curve: Curves.easeOutCubic));
  late final Animation<double> _buttons = CurvedAnimation(parent: _c, curve: const Interval(0.7, 1, curve: Curves.easeOutCubic));

  @override
  void initState() {
    super.initState();
    _c.addListener(() {
      // A small tap as the tick lands.
      if (!_tapped && _c.value >= 0.5) {
        _tapped = true;
        HapticFeedback.mediumImpact();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_c.status == AnimationStatus.dismissed) {
      if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
        _tapped = true;
        _c.value = 1;
      } else {
        _c.forward();
      }
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _rise(Animation<double> a, Widget child) => AnimatedBuilder(
        animation: a,
        builder: (_, child) => Opacity(
          opacity: a.value.clamp(0.0, 1.0),
          child: Transform.translate(offset: Offset(0, 24 * (1 - a.value)), child: child),
        ),
        child: child,
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final green = theme.colorScheme.primary;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 260,
              height: 200,
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned.fill(child: AnimatedBuilder(
                animation: _c,
                builder: (_, __) => CustomPaint(
                  painter: _SentPainter(
                    color: green,
                    accent: theme.colorScheme.tertiary,
                    circle: _circle.value,
                    tick: _tick.value,
                    burst: _burst.value,
                  ),
                ),
              )),
                // Ari celebrates the sent application, then idles
                const Positioned(right: -24, bottom: -8, child: AriAnimation(mood: AriMood.celebrate, size: 110)),
              ]),
            ),
            const SizedBox(height: 16),
            _rise(
              _title,
              Text(
                widget.title,
                style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 12),
            _rise(
              _message,
              Text(
                widget.message,
                style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 40),
            _rise(_buttons, Column(children: widget.actions)),
          ],
        ),
      ),
    );
  }
}

class _SentPainter extends CustomPainter {
  final Color color;
  final Color accent;
  final double circle;
  final double tick;
  final double burst;

  _SentPainter({required this.color, required this.accent, required this.circle, required this.tick, required this.burst});

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    const radius = 46.0;

    // The ring that spreads out and fades.
    if (burst > 0 && burst < 1) {
      canvas.drawCircle(
        center,
        radius + 44 * burst,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3 * (1 - burst)
          ..color = color.withValues(alpha: 0.5 * (1 - burst)),
      );

      // Sparks flying out, alternating the two colours.
      for (var i = 0; i < 10; i++) {
        final angle = (i / 10) * 2 * math.pi - math.pi / 2;
        final distance = radius + 12 + 40 * burst;
        final spark = center + Offset(math.cos(angle), math.sin(angle)) * distance;
        canvas.drawCircle(
          spark,
          (i.isEven ? 4.0 : 3.0) * (1 - burst),
          Paint()..color = (i.isEven ? color : accent).withValues(alpha: 1 - burst),
        );
      }
    }

    // The filled circle, popping in with a little overshoot.
    if (circle > 0) {
      canvas.drawCircle(center, radius * circle, Paint()..color = color);
    }

    // The tick, drawn from its short leg to its long one.
    if (tick > 0) {
      final path = Path()
        ..moveTo(center.dx - 20, center.dy + 2)
        ..lineTo(center.dx - 6, center.dy + 16)
        ..lineTo(center.dx + 21, center.dy - 14);
      final metric = path.computeMetrics().first;
      canvas.drawPath(
        metric.extractPath(0, metric.length * tick),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 7
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = Colors.white,
      );
    }
  }

  @override
  bool shouldRepaint(_SentPainter old) =>
      old.circle != circle || old.tick != tick || old.burst != burst || old.color != color;
}
