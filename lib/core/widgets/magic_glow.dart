import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Marks something the AI just improved: a bright edge sweeps around it once and fades into a
/// steady soft glow. With the system's "remove animations" setting, only the steady glow shows.
class MagicGlow extends StatefulWidget {
  /// Glowing (it sweeps once when this turns true).
  final bool active;
  final Widget child;
  final double radius;

  const MagicGlow({super.key, required this.active, required this.child, this.radius = 12});

  @override
  State<MagicGlow> createState() => _MagicGlowState();
}

class _MagicGlowState extends State<MagicGlow> with SingleTickerProviderStateMixin {
  // Created up front: made lazily, a card that never glowed created it while being disposed.
  late final AnimationController _c;

  @override
  void didUpdateWidget(MagicGlow old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active) {
      if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
        _c.value = 1;
      } else {
        _c.forward(from: 0);
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800));
    if (widget.active) _c.value = 1;
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.active) return widget.child;
    final scheme = Theme.of(context).colorScheme;
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) {
        final t = Curves.easeOut.transform(_c.value);
        // Brightest at the start of the sweep, settling to a soft steady glow.
        final pulse = math.sin(math.min(1, _c.value * 1.4) * math.pi);
        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            boxShadow: [
              BoxShadow(
                color: scheme.primary.withValues(alpha: 0.18 + 0.32 * pulse),
                blurRadius: 10 + 14 * pulse,
                spreadRadius: 1 * pulse,
              ),
            ],
          ),
          child: CustomPaint(
            foregroundPainter: _SweepBorder(
              progress: t,
              radius: widget.radius,
              colors: [scheme.primary, scheme.tertiary, Colors.white],
              settled: scheme.primary,
            ),
            child: child,
          ),
        );
      },
    );
  }
}

class _SweepBorder extends CustomPainter {
  final double progress;
  final double radius;
  final List<Color> colors;
  final Color settled;

  _SweepBorder({required this.progress, required this.radius, required this.colors, required this.settled});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect.deflate(1), Radius.circular(radius));
    // The steady edge it settles into.
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = settled.withValues(alpha: 0.6 * progress),
    );
    if (progress >= 1) return;
    // The bright band travelling once around the edge.
    final shader = SweepGradient(
      colors: [Colors.transparent, ...colors, Colors.transparent],
      stops: const [0.0, 0.08, 0.14, 0.2, 0.26],
      transform: GradientRotation(progress * 2 * math.pi * 1.25),
    ).createShader(rect);
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..shader = shader
        ..color = Colors.white.withValues(alpha: 1 - progress),
    );
  }

  @override
  bool shouldRepaint(_SweepBorder old) => old.progress != progress;
}
