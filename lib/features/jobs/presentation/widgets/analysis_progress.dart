import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_controller.dart';

/// What the analysis is doing while it runs: a page being scanned, and the steps it goes through,
/// each ticked off in turn (as on the website). The server answers in one go with nothing to report
/// on the way, so the steps advance on a timer and the last one waits for the result: it never
/// claims to be finished before it is.
class AnalysisProgress extends StatefulWidget {
  final String jobTitle;
  final bool hasCoverLetter;

  /// How long each step shows before the next (shorter in tests).
  final Duration stepDuration;

  const AnalysisProgress({
    super.key,
    required this.jobTitle,
    required this.hasCoverLetter,
    this.stepDuration = const Duration(milliseconds: 3200),
  });

  @override
  State<AnalysisProgress> createState() => _AnalysisProgressState();
}

class _AnalysisProgressState extends State<AnalysisProgress> with SingleTickerProviderStateMixin {
  late final AnimationController _scan;
  Timer? _timer;
  int _step = 0;

  @override
  void initState() {
    super.initState();
    _scan = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));
    _timer = Timer.periodic(widget.stepDuration, (_) {
      // Stops on the last step until the result arrives.
      if (_step < 3) setState(() => _step++);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!(MediaQuery.maybeDisableAnimationsOf(context) ?? false) && !_scan.isAnimating) {
      _scan.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scan.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final job = widget.jobTitle.trim().isEmpty ? l10n.theJob : widget.jobTitle.trim();
    final steps = [
      l10n.analysisStepJob(job),
      l10n.analysisStepCv,
      widget.hasCoverLetter ? l10n.analysisStepLetter : l10n.analysisStepNoLetter,
      l10n.analysisStepScore,
    ];

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // A page with a light scanning down it.
            SizedBox(
              width: 96,
              height: 120,
              child: AnimatedBuilder(
                animation: _scan,
                builder: (context, _) => CustomPaint(
                  painter:
                      _ScanPainter(progress: _scan.value, page: scheme.surfaceContainerHighest, line: scheme.primary),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(l10n.analyzing, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 20),
            for (var i = 0; i < steps.length; i++)
              _StepRow(
                  text: steps[i],
                  state: i < _step ? _StepState.done : (i == _step ? _StepState.active : _StepState.waiting)),
            const SizedBox(height: 16),
            Text(
              l10n.analyzingDetail,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

enum _StepState { done, active, waiting }

class _StepRow extends StatelessWidget {
  final String text;
  final _StepState state;

  const _StepRow({required this.text, required this.state});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final waiting = state == _StepState.waiting;
    return AnimatedOpacity(
      opacity: waiting ? 0.4 : 1,
      duration: const Duration(milliseconds: 400),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            SizedBox(
              width: 22,
              height: 22,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, a) => ScaleTransition(scale: a, child: child),
                child: switch (state) {
                  _StepState.done =>
                    Icon(Icons.check_circle, key: const ValueKey('done'), color: scheme.primary, size: 22),
                  _StepState.active => Padding(
                      key: const ValueKey('active'),
                      padding: const EdgeInsets.all(2),
                      child: CircularProgressIndicator(strokeWidth: 2.5, color: scheme.primary),
                    ),
                  _StepState.waiting =>
                    Icon(Icons.radio_button_unchecked, key: const ValueKey('waiting'), color: scheme.outline, size: 22),
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: state == _StepState.active ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A page with text lines and a light sweeping down over it.
class _ScanPainter extends CustomPainter {
  final double progress;
  final Color page;
  final Color line;

  _ScanPainter({required this.progress, required this.page, required this.line});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(10));
    canvas.drawRRect(rect, Paint()..color = page);

    // Text lines on the page.
    final text = Paint()
      ..color = line.withValues(alpha: 0.25)
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 7; i++) {
      final y = 18.0 + i * 14;
      final end = size.width - 14 - (i % 3 == 2 ? 26 : (i % 2) * 10);
      canvas.drawLine(Offset(14, y), Offset(end, y), text);
    }

    // The scanning light.
    final y = 6 + (size.height - 12) * progress;
    canvas.save();
    canvas.clipRRect(rect);
    canvas.drawRect(
      Rect.fromLTWH(0, y - 18, size.width, 18),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [line.withValues(alpha: 0), line.withValues(alpha: 0.28)],
        ).createShader(Rect.fromLTWH(0, y - 18, size.width, 18)),
    );
    canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        Paint()
          ..color = line
          ..strokeWidth = 2.5);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ScanPainter old) => old.progress != progress;
}
