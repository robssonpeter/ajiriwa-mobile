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

/// What an added fix shows of its text: a whole letter starts with its date, name and address
/// lines, so the preview starts at the greeting or the first real sentence instead.
String fixPreview(String text) {
  final lines = text.trim().split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
  if (lines.length <= 3) return lines.join('\n');
  final start = lines.indexWhere((l) =>
      RegExp(r'^(dear|to whom|hello|mpendwa|ndugu)\b', caseSensitive: false).hasMatch(l) || l.length >= 60);
  return lines.sublist(start < 0 ? 0 : start).join('\n');
}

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

  /// Its place in the list (1, 2, 3...), shown until it is added.
  final int? number;

  /// The screen moved here as the next fix to add: outlined, so the eye finds it.
  final bool highlighted;

  const FixCard({
    super.key,
    required this.fix,
    required this.jobSlug,
    required this.jobTitle,
    required this.handlers,
    this.onApplied,
    this.onUnlock,
    this.api,
    this.number,
    this.highlighted = false,
  });

  @override
  State<FixCard> createState() => _FixCardState();
}

class _FixCardState extends State<FixCard> {
  late final TextEditingController _text = TextEditingController(text: widget.fix.shownText);
  late bool _applied = widget.fix.applied;
  bool _busy = false;

  /// The text now in the application (what Edit replaces, and what the added card shows).
  late String _usedText = widget.fix.shownText;

  /// Editing an added fix in place (Save puts the new text into the application).
  bool _editing = false;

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
    // Saving an edit replaces the text this fix put in before, wherever it went
    final replacing = _applied ? _usedText : (fix.action == 'add' ? '' : fix.before);
    if (fix.isCv) {
      if (result.optimizationId != null) handlers.onCvFixed?.call(result.optimizationId!);
    } else if (fix.isCoverLetter) {
      handlers.onCoverLetterFix?.call(replacing, text);
    } else if (fix.isScreening && fix.screeningId != null) {
      handlers.onScreeningFix?.call(fix.screeningId!, text);
    }
    final firstTime = !_applied;
    setState(() {
      _applied = true;
      _justApplied = true;
      _editing = false;
      _usedText = text;
    });
    if (firstTime) widget.onApplied?.call(fix);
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

    final done = _applied && !_editing;
    final borderColor = done
        ? scheme.primary.withValues(alpha: 0.6)
        : widget.highlighted
            ? scheme.primary
            : scheme.outlineVariant;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: MagicGlow(
        active: _justApplied,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          decoration: BoxDecoration(
            color: done ? scheme.primary.withValues(alpha: 0.06) : theme.cardTheme.color ?? scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor, width: widget.highlighted && !done ? 2 : 1),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: done ? _added(context, where) : _open(context, where),
          ),
        ),
      ),
    );
  }

  /// Added: a "done" sentence, the text now in the application, and Edit.
  Widget _added(BuildContext context, String where) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final fix = widget.fix;
    final title = fix.isCv
        ? l10n.fixDoneCv
        : fix.isCoverLetter
            ? l10n.fixDoneCoverLetter
            : l10n.fixDoneAnswer;
    final note = fix.isCv
        ? l10n.fixInCvNow
        : fix.isCoverLetter
            ? l10n.fixInCoverLetterNow
            : l10n.fixInAnswerNow;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          CircleAvatar(
            radius: 13,
            backgroundColor: scheme.primary,
            child: Icon(Icons.check_rounded, size: 17, color: scheme.onPrimary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(note, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
            ]),
          ),
        ]),
        if (_usedText.trim().isNotEmpty) ...[
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(fixPreview(_usedText), maxLines: 3, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodyMedium),
          ),
        ],
        const SizedBox(height: 4),
        Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
          if (_justApplied)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                [l10n.fixImprovedWithAi, if ((fix.impact ?? 0) > 0) '+${fix.impact}'].join(' · '),
                style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ),
          // A CV change is in the job's CV copy: it is edited there (Preview on the application)
          if (!fix.isCv)
            TextButton.icon(
              onPressed: () => setState(() {
                _text.text = _usedText;
                _editing = true;
              }),
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: Text(l10n.fixEdit),
            ),
        ]),
      ],
    );
  }

  /// Not added yet (or being edited): the problem, the text to use, Use this / Ask Ari.
  Widget _open(BuildContext context, String where) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final fix = widget.fix;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (fix.locked)
            Icon(Icons.lock_outline, size: 22, color: scheme.onSurfaceVariant)
          else
            Container(
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: scheme.primary, width: 1.6)),
              child: widget.number == null
                  ? Icon(Icons.auto_fix_high_rounded, size: 14, color: scheme.primary)
                  : Text('${widget.number}',
                      style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w700, fontSize: 13)),
            ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(fix.title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          ),
        ]),
        if (fix.why.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 36),
            child: Text(fix.why, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
          ),
        const SizedBox(height: 12),
        if (fix.locked)
          Row(
            children: [
              Expanded(child: Text(l10n.fixLocked, style: theme.textTheme.bodySmall)),
              if (widget.onUnlock != null) TextButton(onPressed: widget.onUnlock, child: Text(l10n.unlockAnalysis)),
            ],
          )
        else ...[
          TextField(
            controller: _text,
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
            FilledButton(
              // Nothing to use until something is written here (or comes back from Ari)
              onPressed: _busy || _text.text.trim().isEmpty ? null : _use,
              child: _busy ? const AppLoader.inline() : Text(_editing ? l10n.fixSave : l10n.fixUseThis),
            ),
            if (_editing)
              TextButton(onPressed: () => setState(() => _editing = false), child: Text(l10n.cancel))
            else
              TextButton.icon(
                onPressed: _ask,
                icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
                label: Text(l10n.fixAskAssistant),
              ),
          ]),
        ],
      ],
    );
  }
}
