import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// The app's loading indicator: three dots bouncing one after the other, as the website's Loader
/// (Tailwind's animate-bounce, 0.1s apart). Use it in place of a spinner.
///
/// [AppLoader.new] is the page/section loader in the brand colour. [AppLoader.inline] is small,
/// for buttons and rows, and takes the colour of the text around it (white on a filled button,
/// green on a text button), so it fits light and dark mode alike.
class AppLoader extends StatefulWidget {
  /// Dot colour; by default the brand colour (page) or the surrounding text colour (inline).
  final Color? color;
  final double dotSize;
  final double gap;
  final bool _inline;

  const AppLoader({super.key, this.color, this.dotSize = 10, this.gap = 8}) : _inline = false;

  const AppLoader.inline({super.key, this.color, this.dotSize = 6, this.gap = 4}) : _inline = true;

  @override
  State<AppLoader> createState() => _AppLoaderState();
}

class _AppLoaderState extends State<AppLoader> with SingleTickerProviderStateMixin {
  // animate-bounce: 1s; down with cubic-bezier(0.8,0,1,1), up with cubic-bezier(0,0,0.2,1).
  static const _down = Cubic(0.8, 0, 1, 1);
  static const _up = Cubic(0, 0, 0.2, 1);
  static const _delays = [0.1, 0.2, 0.3];

  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 1));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Holds still with the system's "remove animations" setting.
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// How high a dot is (1 at the top, 0 resting) at time [t] of the 1s cycle.
  static double _lift(double t) =>
      t < 0.5 ? 1 - _down.transform(t / 0.5) : _up.transform((t - 0.5) / 0.5);

  @override
  Widget build(BuildContext context) {
    final color = widget.color ??
        (widget._inline
            ? (DefaultTextStyle.of(context).style.color ?? IconTheme.of(context).color ?? Theme.of(context).colorScheme.primary)
            : Theme.of(context).colorScheme.primary);
    final size = widget.dotSize;
    // The web bounces a quarter of the dot; a little more reads better at phone sizes.
    final travel = size * 0.6;

    return ExcludeSemantics(
      child: SizedBox(
        height: size + travel,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) => Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < 3; i++) ...[
                if (i > 0) SizedBox(width: widget.gap),
                Transform.translate(
                  offset: Offset(0, -travel * _lift((_c.value - _delays[i]) % 1.0)),
                  child: Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The shimmer every skeleton uses, with colours from the theme so it reads in light and dark mode.
class Skeleton extends StatelessWidget {
  final Widget child;

  const Skeleton({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Shimmer.fromColors(
      baseColor: dark ? scheme.surfaceContainerHighest : scheme.outlineVariant.withValues(alpha: 0.6),
      highlightColor: dark ? scheme.surfaceContainerHigh.withValues(alpha: 0.4) : scheme.surface,
      period: const Duration(milliseconds: 1400),
      child: child,
    );
  }
}

/// Content that has just replaced its skeleton (or a loader): fades in and rises a little, once.
///
/// Wrap a screen's whole body with [ready] false while it shows its skeleton: the skeleton shows as
/// it is, and the content plays the reveal when [ready] turns true. Rebuilding it afterwards (new
/// data, saving, loading more) does not play it again; going back to loading and out again does.
class ContentReveal extends StatefulWidget {
  final Widget child;
  final bool ready;
  final Duration delay;

  const ContentReveal({super.key, required this.child, this.ready = true, this.delay = Duration.zero});

  @override
  State<ContentReveal> createState() => _ContentRevealState();
}

class _ContentRevealState extends State<ContentReveal> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 380));
  late final Animation<double> _t = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
  bool _started = false;

  bool get _still => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  void _play() {
    if (_still) {
      _c.value = 1;
    } else if (widget.delay == Duration.zero) {
      _c.forward(from: 0);
    } else {
      _c.value = 0;
      Future.delayed(widget.delay, () {
        if (mounted) _c.forward(from: 0);
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (widget.ready) _play();
  }

  @override
  void didUpdateWidget(ContentReveal old) {
    super.didUpdateWidget(old);
    if (widget.ready && !old.ready) _play();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.ready) return widget.child;
    return AnimatedBuilder(
      animation: _t,
      child: widget.child,
      builder: (context, child) => Opacity(
        opacity: _t.value,
        child: Transform.translate(offset: Offset(0, 14 * (1 - _t.value)), child: child),
      ),
    );
  }
}
