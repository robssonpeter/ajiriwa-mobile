import '../l10n/locale_controller.dart';
import 'dart:async';

import 'package:flutter/material.dart';

/// Wraps a loading placeholder. If loading is still going after [delay], a short notice appears
/// above it so a slow connection does not look like a frozen app.
class SlowLoadingNotice extends StatefulWidget {
  final Widget child;
  final VoidCallback onRetry;
  final Duration delay;

  const SlowLoadingNotice({
    super.key,
    required this.child,
    required this.onRetry,
    this.delay = const Duration(seconds: 10),
  });

  @override
  State<SlowLoadingNotice> createState() => _SlowLoadingNoticeState();
}

class _SlowLoadingNoticeState extends State<SlowLoadingNotice> {
  Timer? _timer;
  bool _slow = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.delay, () {
      if (mounted) setState(() => _slow = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_slow) return widget.child;

    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Container(
          width: double.infinity,
          margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(Icons.network_check_rounded, color: scheme.onSurfaceVariant),
              const SizedBox(width: 10),
              Expanded(child: Text(context.l10n.slowConnection)),
              TextButton(onPressed: widget.onRetry, child: Text(context.l10n.tryAgain)),
            ],
          ),
        ),
        Expanded(child: widget.child),
      ],
    );
  }
}

/// Shown above jobs that come from the phone's copy because there is no connection right now.
class OfflineBanner extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const OfflineBanner({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.cloud_off_outlined, color: scheme.onSurfaceVariant),
          const SizedBox(width: 10),
          Expanded(child: Text(message)),
          TextButton(onPressed: onRetry, child: Text(context.l10n.tryAgain)),
        ],
      ),
    );
  }
}
