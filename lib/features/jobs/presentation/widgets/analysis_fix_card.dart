import 'package:flutter/material.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/widgets/magic_glow.dart';
import '../../../../core/l10n/locale_controller.dart';
import '../../../assistant/data/assistant_api.dart';
import '../../../assistant/presentation/assistant_screen.dart';
import '../../data/analysis_fixes_api.dart';
import '../../domain/entities/pre_apply_analysis.dart';
import '../screens/pre_apply_analysis_screen.dart';
import '../../../../core/widgets/app_loader.dart';

/// Blanks the analysis leaves for facts it does not know ("sold [which products]").
final _blank = RegExp(r'\[[^\]]*\]');

/// One fix from the application analysis: the problem, why it matters, the text already written
/// from the candidate's CV (editable), and Use this. Ask Mhudumu opens the assistant on this fix,
/// to talk it through and write it from their real experience.
class FixCard extends StatefulWidget {
  final AnalysisFix fix;
  final String jobSlug;
  final String jobTitle;
  final AnalysisHandlers handlers;

  /// Told when the fix has been applied here (for the expected score).
  final ValueChanged<AnalysisFix>? onApplied;

  /// A locked fix (free preview): buy the full analysis.
  final VoidCallback? onUnlock;

  /// For tests; the server by default.
  final AnalysisFixesApi? api;

  const FixCard({
    super.key,
    required this.fix,
    required this.jobSlug,
    required this.jobTitle,
    required this.handlers,
    this.onApplied,
    this.onUnlock,
    this.api,
  });

  @override
  State<FixCard> createState() => _FixCardState();
}

class _FixCardState extends State<FixCard> {
  late final TextEditingController _text = TextEditingController(text: widget.fix.after);
  late bool _applied = widget.fix.applied;
  bool _busy = false;

  /// Applied in this visit: glows, and counts towards the expected score.
  bool _justApplied = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _use() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final text = _text.text.trim();
    if (_blank.hasMatch(text)) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.fixFillBlanks)));
      return;
    }
    setState(() => _busy = true);
    final fix = widget.fix;
    final result =
        await (widget.api ?? sl<AnalysisFixesApi>()).apply(jobSlug: widget.jobSlug, fixId: fix.id, text: text);
    if (!mounted) return;
    setState(() => _busy = false);
    if (!result.ok) {
      messenger.showSnackBar(SnackBar(content: Text(result.message ?? l10n.somethingWentWrong)));
      return;
    }

    final handlers = widget.handlers;
    if (fix.isCv) {
      if (result.optimizationId != null) handlers.onCvFixed?.call(result.optimizationId!);
    } else if (fix.isCoverLetter) {
      handlers.onCoverLetterFix?.call(fix.action == 'add' ? '' : fix.before, text);
    } else if (fix.isScreening && fix.screeningId != null) {
      handlers.onScreeningFix?.call(fix.screeningId!, text);
    }
    setState(() {
      _applied = true;
      _justApplied = true;
    });
    widget.onApplied?.call(fix);
    messenger.showSnackBar(SnackBar(content: Text(fix.isCv ? l10n.fixAddedToCv : l10n.fixAddedToApplication)));
  }

  /// Talk the fix through with Mhudumu; the text agreed there comes back and is used here.
  Future<void> _ask() async {
    final fix = widget.fix;
    final agreed = await Navigator.of(context).push<String>(MaterialPageRoute(
      builder: (_) => AssistantScreen(
        screen: AssistantScreenContext(
          path: '/browse/jobs?job=${widget.jobSlug}',
          title: widget.jobTitle,
          data: {'job_slug': widget.jobSlug, 'job_title': widget.jobTitle, 'analysis_fix': fix.title},
        ),
        jobTitle: widget.jobTitle,
        firstMessage: context.l10n.askAssistantAboutFix(fix.title, _text.text.trim()),
        fixTitle: fix.title,
      ),
    ));
    if (agreed == null || agreed.trim().isEmpty || !mounted || _applied) return;
    setState(() => _text.text = agreed.trim());
    await _use();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final fix = widget.fix;
    final where = fix.isCv
        ? l10n.fixTargetCv
        : fix.isCoverLetter
            ? l10n.fixTargetCoverLetter
            : l10n.fixTargetScreening;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: MagicGlow(
        active: _justApplied,
        child: Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Icon(_applied ? Icons.check_circle : Icons.auto_fix_high_rounded,
                      size: 20, color: _applied ? scheme.primary : scheme.tertiary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(fix.title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  ),
                ]),
                if (fix.why.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 6, left: 28),
                    child: Text(fix.why, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                  ),
                const SizedBox(height: 12),
                if (fix.locked)
                  Row(
                    children: [
                      Icon(Icons.lock_outline, size: 18, color: scheme.onSurfaceVariant),
                      const SizedBox(width: 8),
                      Expanded(child: Text(l10n.fixLocked, style: theme.textTheme.bodySmall)),
                      if (widget.onUnlock != null)
                        TextButton(onPressed: widget.onUnlock, child: Text(l10n.unlockAnalysis)),
                    ],
                  )
                else ...[
                  TextField(
                    controller: _text,
                    enabled: !_applied,
                    minLines: 2,
                    maxLines: 8,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      labelText: where,
                      // Nothing written yet (a missing cover letter): say how to get it
                      hintText: l10n.fixEmptyHint,
                      hintMaxLines: 2,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      helperText: _blank.hasMatch(_text.text) ? l10n.fixBlanksHint : null,
                      helperMaxLines: 2,
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 8),
                  Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                    if (_applied)
                      Chip(
                        avatar: Icon(_justApplied ? Icons.auto_awesome : Icons.check, size: 18, color: scheme.primary),
                        label: Text([
                          _justApplied ? l10n.fixImprovedWithAi : l10n.fixApplied,
                          if (_justApplied && (fix.impact ?? 0) > 0) '+${fix.impact}',
                        ].join(' · ')),
                      )
                    else
                      FilledButton(
                        // Nothing to use until something is written here (or comes back from Ari)
                        onPressed: _busy || _text.text.trim().isEmpty ? null : _use,
                        child: _busy
                            ? const AppLoader.inline()
                            : Text(l10n.fixUseThis),
                      ),
                    TextButton.icon(
                      onPressed: _ask,
                      icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
                      label: Text(l10n.fixAskAssistant),
                    ),
                  ]),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
