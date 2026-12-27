import 'dart:async';

import 'package:flutter/material.dart';

/// Ari, the assistant, animated (transparent animated WebP clips from the office's 3D model).
enum AriMood { walkIn, idle, thinking, celebrate }

const _clips = {
  AriMood.walkIn: 'assets/ari/ari_walk_in.webp',
  AriMood.idle: 'assets/ari/ari_idle.webp',
  AriMood.thinking: 'assets/ari/ari_thinking.webp',
  AriMood.celebrate: 'assets/ari/ari_celebrate.webp',
};

/// Plays [mood]. A walk-in or a celebration plays once and then Ari idles; idle and thinking loop.
class AriAnimation extends StatefulWidget {
  final AriMood mood;
  final double size;

  const AriAnimation({super.key, this.mood = AriMood.idle, this.size = 140});

  @override
  State<AriAnimation> createState() => _AriAnimationState();
}

class _AriAnimationState extends State<AriAnimation> {
  static const _once = {AriMood.walkIn: Duration(milliseconds: 2450), AriMood.celebrate: Duration(milliseconds: 1450)};
  late AriMood _showing = widget.mood;
  int _run = 0;

  @override
  void initState() {
    super.initState();
    _scheduleIdle();
  }

  @override
  void didUpdateWidget(AriAnimation old) {
    super.didUpdateWidget(old);
    if (old.mood != widget.mood) {
      _showing = widget.mood;
      _scheduleIdle();
    }
  }

  Timer? _toIdle;

  void _scheduleIdle() {
    _run++;
    _toIdle?.cancel();
    final d = _once[_showing];
    if (d == null) return;
    _toIdle = Timer(d, () {
      if (mounted) setState(() => _showing = AriMood.idle);
    });
  }

  @override
  void dispose() {
    _toIdle?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Reduced motion: a still Ari (the idle clip's first frame would still animate, so the avatar).
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      return Image.asset('assets/ari/ari_avatar.png', width: widget.size, height: widget.size);
    }
    return Image.asset(
      _clips[_showing]!,
      // A new key restarts the clip from frame 1 each time the mood is set.
      key: ValueKey('$_showing-$_run'),
      width: widget.size,
      height: widget.size,
      gaplessPlayback: true,
      filterQuality: FilterQuality.medium,
    );
  }
}

/// The assistant button: white with a green outline, Ari waving, blinking and looking about in an
/// ~8 s loop (wave, idle, idle, head-tilt, idle) so it doesn't repeat every second.
class AriButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String tooltip;

  const AriButton({super.key, required this.onPressed, required this.tooltip});

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return FloatingActionButton(
      heroTag: 'assistant',
      tooltip: tooltip,
      onPressed: onPressed,
      backgroundColor: Colors.white,
      foregroundColor: Theme.of(context).colorScheme.primary,
      // The usual rounded-square button shape, white with a green outline
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Theme.of(context).colorScheme.primary, width: 2.5),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.asset(
          still ? 'assets/ari/ari_avatar.png' : 'assets/ari/ari_wave_loop.webp',
          width: 50,
          height: 50,
          fit: BoxFit.cover,
          gaplessPlayback: true,
          filterQuality: FilterQuality.medium,
        ),
      ),
    );
  }
}

/// Ari's face as a small round avatar (assistant button, chat).
class AriAvatar extends StatelessWidget {
  final double size;

  const AriAvatar({super.key, this.size = 40});

  @override
  Widget build(BuildContext context) =>
      ClipOval(child: Image.asset('assets/ari/ari_avatar.png', width: size, height: size, fit: BoxFit.cover));
}
