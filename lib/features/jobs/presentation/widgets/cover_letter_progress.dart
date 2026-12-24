import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/locale_controller.dart';
import '../../data/cover_letter_progress_api.dart';
import '../../../../core/widgets/app_loader.dart';

/// What the cover letter's minute-long wait is doing: the server's stage ("Writing your first draft")
/// and, once it is worth showing, the seconds so far. A bare spinner for that long read as a hang.
class CoverLetterProgress extends StatefulWidget {
  final String? progressId;

  /// For tests: answers the stage instead of asking the server
  final Future<String?> Function(String progressId)? stageOf;

  /// For tests: the clock the seconds are counted on
  final DateTime Function() now;

  const CoverLetterProgress({super.key, this.progressId, this.stageOf, this.now = DateTime.now});

  @override
  State<CoverLetterProgress> createState() => _CoverLetterProgressState();
}

class _CoverLetterProgressState extends State<CoverLetterProgress> {
  Timer? _timer;
  late final DateTime _started;
  String? _stage;
  int _seconds = 0;
  bool _asking = false;
  int _ticks = 0;

  @override
  void initState() {
    super.initState();
    _started = widget.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  Future<void> _tick() async {
    if (!mounted) return;
    _ticks++;
    setState(() => _seconds = widget.now().difference(_started).inSeconds);

    // Ask the server every other second
    final id = widget.progressId;
    if (id == null || _asking || _ticks.isOdd) return;
    _asking = true;
    try {
      final stage = await (widget.stageOf ?? sl<CoverLetterProgressApi>().stage)(id);
      if (mounted && stage != null && stage != _stage) setState(() => _stage = stage);
    } finally {
      _asking = false;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _label(BuildContext context) {
    final l10n = context.l10n;
    switch (_stage) {
      case 'reading':
        return l10n.coverLetterStageReading;
      case 'drafting':
        return l10n.coverLetterStageDrafting;
      case 'polishing':
        return l10n.coverLetterStagePolishing;
      case 'checking':
        return l10n.coverLetterStageChecking;
      case 'fixing':
        return l10n.coverLetterStageFixing;
      default:
        return l10n.coverLetterStageStarting;
    }
  }

  @override
  Widget build(BuildContext context) {
    final label = _label(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          AppLoader.inline(color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _seconds >= 5 ? '$label… ${_seconds}s' : '$label…',
              style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}
