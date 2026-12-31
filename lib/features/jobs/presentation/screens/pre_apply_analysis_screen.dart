import '../../data/analysis_fixes_api.dart';
import '../../../assistant/presentation/assistant_screen.dart';
import '../../../assistant/data/assistant_api.dart';
import '../../../payments/presentation/unlock_feature.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/l10n/locale_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/pre_apply_analysis.dart';
import '../bloc/pre_apply_bloc.dart';
import '../bloc/pre_apply_event.dart';
import '../bloc/pre_apply_state.dart';
import '../widgets/analysis_fix_card.dart';
import '../widgets/analysis_progress.dart';
import '../../../../core/widgets/app_loader.dart';

/// What the analysis can do to the application it was opened from: a fix is applied straight into
/// it, and a re-check reads its current state.
class AnalysisHandlers {
  /// A cover letter fix: replace [before] with [text] (or add [text] when [before] is empty).
  final void Function(String before, String text)? onCoverLetterFix;

  /// An answer to a screening question.
  final void Function(int screeningId, String text)? onScreeningFix;

  /// A CV fix went into the job's CV copy [optimizationId]: the application sends that CV now.
  final void Function(int optimizationId)? onCvFixed;

  /// Told whenever an analysis is shown (its score, rechecks left and which fixes are applied), so
  /// the application can say what was improved.
  final void Function(PreApplyAnalysis analysis)? onAnalysisShown;

  /// The application's cover letter and answers as they are now, for "Check again".
  final String? Function()? coverLetter;
  final Map<String, dynamic>? Function()? screeningResponses;

  const AnalysisHandlers({
    this.onCoverLetterFix,
    this.onScreeningFix,
    this.onCvFixed,
    this.onAnalysisShown,
    this.coverLetter,
    this.screeningResponses,
  });
}

class PreApplyAnalysisScreen extends StatelessWidget {
  /// For buying the full analysis for this one job.
  final int? jobId;
  final String jobSlug;
  final String jobTitle;
  final String? coverLetter;
  final Map<String, dynamic>? screeningResponses;
  final int? cvOptimizationId;

  /// Run a fresh analysis even with an empty cover letter and no screening answers (the user
  /// tapped Analyze on the form). Without it, a screen opened with nothing to analyse only loads
  /// an earlier result.
  final bool runNow;

  /// Show the stored analysis of this job if there is one, and run a new check only when there is
  /// none (the apply screen: opening it again must not spend another AI call).
  final bool runIfMissing;

  /// Set when opened from the apply screen, so fixes go straight into the application.
  final AnalysisHandlers handlers;

  const PreApplyAnalysisScreen({
    Key? key,
    this.jobId,
    required this.jobSlug,
    required this.jobTitle,
    this.coverLetter,
    this.screeningResponses,
    this.cvOptimizationId,
    this.runNow = false,
    this.runIfMissing = false,
    this.handlers = const AnalysisHandlers(),
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
        create: (_) {
          final bloc = sl<PreApplyBloc>();
          // If we have content to analyse, run fresh analysis; otherwise load existing
          if (runNow || (!runIfMissing && (coverLetter != null || screeningResponses != null))) {
            bloc.add(RunAnalysisEvent(
              jobSlug: jobSlug,
              coverLetter: coverLetter,
              screeningResponses: screeningResponses,
              cvOptimizationId: cvOptimizationId,
            ));
          } else {
            bloc.add(LoadExistingAnalysisEvent(jobSlug));
          }
          return bloc;
        },
        child: BlocListener<PreApplyBloc, PreApplyState>(
          // Nothing stored for this job yet: check it now.
          listenWhen: (_, state) => runIfMissing && state is PreApplyNoExisting,
          listener: (context, _) => context.read<PreApplyBloc>().add(RunAnalysisEvent(
                jobSlug: jobSlug,
                coverLetter: handlers.coverLetter?.call() ?? coverLetter,
                screeningResponses: handlers.screeningResponses?.call() ?? screeningResponses,
                cvOptimizationId: cvOptimizationId,
              )),
          child: _PreApplyAnalysisView(
            jobId: jobId,
            jobSlug: jobSlug,
            jobTitle: jobTitle,
            handlers: handlers,
            recheck: () => RunAnalysisEvent(
              jobSlug: jobSlug,
              coverLetter: handlers.coverLetter?.call() ?? coverLetter,
              screeningResponses: handlers.screeningResponses?.call() ?? screeningResponses,
              cvOptimizationId: cvOptimizationId,
            ),
          ),
        ));
  }
}

class _PreApplyAnalysisView extends StatefulWidget {
  final int? jobId;
  final String jobSlug;
  final String jobTitle;
  final AnalysisHandlers handlers;
  final RunAnalysisEvent Function() recheck;
  const _PreApplyAnalysisView(
      {this.jobId, required this.jobSlug, required this.jobTitle, required this.handlers, required this.recheck});

  @override
  State<_PreApplyAnalysisView> createState() => _PreApplyAnalysisViewState();
}

class _PreApplyAnalysisViewState extends State<_PreApplyAnalysisView> {
  String get jobSlug => widget.jobSlug;
  String get jobTitle => widget.jobTitle;
  AnalysisHandlers get handlers => widget.handlers;
  RunAnalysisEvent Function() get recheck => widget.recheck;

  final _fixesKey = GlobalKey();

  /// Fixes added (in an earlier visit or this one), for the progress and the next one to add.
  final Set<String> _added = {};
  String? _addedFor; // the analysis _added was read from

  /// One key per fix, to scroll to the next one; and the one the screen moved to.
  final Map<String, GlobalKey> _fixKeys = {};
  String? _highlighted;

  void _syncAdded(PreApplyAnalysis analysis) {
    final tag = '${analysis.analyzedAt?.millisecondsSinceEpoch}-${analysis.fixes.length}';
    if (_addedFor == tag) return;
    _addedFor = tag;
    _added
      ..clear()
      ..addAll(analysis.fixes.where((f) => f.applied).map((f) => f.id));
    handlers.onAnalysisShown?.call(analysis);
  }

  List<AnalysisFix> _openFixes(PreApplyAnalysis a) => a.fixes.where((f) => !f.locked).toList();

  /// The next fix still to add: after [after] in the list, else the first one left.
  AnalysisFix? _nextFix(PreApplyAnalysis a, {String? after}) {
    final open = _openFixes(a).where((f) => !_added.contains(f.id)).toList();
    if (open.isEmpty) return null;
    if (after != null) {
      final all = _openFixes(a);
      final from = all.indexWhere((f) => f.id == after);
      for (final f in all.skip(from + 1)) {
        if (!_added.contains(f.id)) return f;
      }
    }
    return open.first;
  }

  /// Brings [fix] into view and outlines it (no movement when the phone asks for less motion).
  void _goTo(AnalysisFix? fix) {
    if (fix == null) return;
    setState(() => _highlighted = fix.id);
    final target = _fixKeys[fix.id]?.currentContext;
    if (target == null) return;
    final still = MediaQuery.of(context).disableAnimations;
    Scrollable.ensureVisible(target,
        alignment: 0.08,
        duration: still ? Duration.zero : const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic);
  }

  void _onFixAdded(PreApplyAnalysis analysis, AnalysisFix fix) {
    setState(() {
      _added.add(fix.id);
      _gains[fix.id] = fix.impact ?? 0;
      if (_highlighted == fix.id) _highlighted = null;
    });
    // A moment to see it added, then on to the next one (not while typing in another box)
    Future.delayed(const Duration(milliseconds: 400), () {
      if (!mounted || FocusManager.instance.primaryFocus?.context?.widget is EditableText) return;
      _goTo(_nextFix(analysis, after: fix.id));
    });
  }

  /// Points the fixes applied in this visit are expected to add (until Check again scores it).
  final Map<String, int> _gains = {};
  int get _expectedGain => _gains.values.fold(0, (a, b) => a + b);

  /// What the user did with each missing keyword in this visit.
  final Map<String, _KeywordChoice> _keywords = {};

  /// The free preview opens one fix: buy the full analysis for this job (or a plan), then show it.
  Future<void> _unlock() async {
    final bloc = context.read<PreApplyBloc>();
    final unlocked = await offerFeatureUnlock(
      context,
      featureKey: 'pre_application_analysis',
      featureName: context.l10n.featureAnalysis,
      jobId: widget.jobId,
      onSeePlans: () => context.push('/subscription'),
    );
    // Paid: the server reveals the stored analysis (no second wait).
    if (unlocked && mounted) bloc.add(recheck());
  }

  Future<void> _onKeyword(String keyword) async {
    final choice = await showModalBottomSheet<_KeywordChoice>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => _KeywordSheet(keyword: keyword, canMention: handlers.onCoverLetterFix != null),
    );
    if (choice == null || !mounted) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    switch (choice) {
      case _KeywordChoice.skill:
        final result = await sl<AnalysisFixesApi>().keyword(jobSlug: jobSlug, keyword: keyword, choice: 'skill');
        if (!mounted) return;
        if (!result.ok) {
          messenger.showSnackBar(SnackBar(content: Text(result.message ?? l10n.somethingWentWrong)));
          return;
        }
        setState(() => _keywords[keyword] = _KeywordChoice.skill);
        messenger.showSnackBar(SnackBar(content: Text(l10n.keywordAdded)));
      case _KeywordChoice.letter:
        // Work out one true sentence with Mhudumu; Use this there puts it into the cover letter.
        final text = await Navigator.of(context).push<String>(MaterialPageRoute(
          builder: (_) => AssistantScreen(
            screen: AssistantScreenContext(
              path: '/browse/jobs?job=$jobSlug',
              title: jobTitle,
              data: {'job_slug': jobSlug, 'job_title': jobTitle, 'analysis_fix': l10n.keywordFixTitle(keyword)},
            ),
            jobTitle: jobTitle,
            firstMessage: l10n.keywordAskAssistant(keyword),
            fixTitle: l10n.keywordFixTitle(keyword),
          ),
        ));
        if (text == null || text.trim().isEmpty || !mounted) return;
        handlers.onCoverLetterFix?.call('', text.trim());
        setState(() => _keywords[keyword] = _KeywordChoice.letter);
        messenger.showSnackBar(SnackBar(content: Text(l10n.fixAddedToApplication)));
      case _KeywordChoice.notMine:
        setState(() => _keywords[keyword] = _KeywordChoice.notMine);
        // Remembered for this job, so a re-check does not list it again.
        sl<AnalysisFixesApi>().keyword(jobSlug: jobSlug, keyword: keyword, choice: 'dismiss');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.applicationAnalysis),
        centerTitle: false,
      ),
      bottomNavigationBar: BlocBuilder<PreApplyBloc, PreApplyState>(
        builder: (context, state) => state is PreApplyLoaded
            ? _bottomBar(context, state.analysis, recheckLocked: state.recheckLocked)
            : const SizedBox.shrink(),
      ),
      body: BlocBuilder<PreApplyBloc, PreApplyState>(
        builder: (context, state) => ContentReveal(
          ready: !(state is PreApplyLoading || state is PreApplyInitial || state is PreApplyAnalyzing),
          child: Builder(builder: (context) {
          if (state is PreApplyLoading || state is PreApplyInitial) {
            return const Center(child: AppLoader());
          }

          if (state is PreApplyAnalyzing) {
            return AnalysisProgress(
              jobTitle: jobTitle,
              hasCoverLetter: (handlers.coverLetter?.call() ?? '').trim().isNotEmpty,
            );
          }

          if (state is PreApplyNoExisting) {
            return _buildRunPrompt(context);
          }

          if (state is PreApplyError) {
            return _buildError(context, state);
          }

          if (state is PreApplyLoaded) {
            return _buildResults(context, state.analysis, recheckLocked: state.recheckLocked);
          }

          return const SizedBox.shrink();
        })),
      ),
    );
  }

  /// The fixed bar under the analysis: how far along the fixes are and the one next step.
  /// Fixes left: Back to application + Next fix. All added: Back to application + Check again.
  /// No fixes: Back to application.
  Widget _bottomBar(BuildContext context, PreApplyAnalysis analysis, {bool recheckLocked = false}) {
    // The bar is built before the page body: read which fixes are added here too, or it showed
    // "0 of 2 added" (and a Next fix going nowhere) under fixes already added.
    _syncAdded(analysis);
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final open = _openFixes(analysis);
    final added = open.where((f) => _added.contains(f.id)).length;
    final left = open.length - added;
    final noChecksLeft = recheckLocked || (!analysis.unlimitedRechecks && (analysis.freeRechecksLeft ?? 1) <= 0);
    final fromApplication = handlers.onCoverLetterFix != null;
    // An older analysis has no fixes to add, only things to improve by hand in the application
    final improveByHand = open.isEmpty &&
        uniqueLines([...analysis.cons, ...analysis.improvementTips]).isNotEmpty;
    final back = Text(improveByHand
        ? l10n.improveMyApplication
        : fromApplication
            ? l10n.backToApplication
            : l10n.backToJob);
    void goBack() => Navigator.of(context).pop();

    // Free checks used up: buy the analysis again (a new check, and new free re-checks), then it
    // checks straight away; instead of a dead "No checks left".
    final Widget checkAgain = noChecksLeft
        ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
            OutlinedButton.icon(
              onPressed: _unlock,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(l10n.buyAnotherCheck),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(l10n.noChecksLeft,
                  textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
            ),
          ])
        : OutlinedButton.icon(
            onPressed: () {
              setState(_gains.clear);
              context.read<PreApplyBloc>().add(recheck());
            },
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: Text(!analysis.unlimitedRechecks && analysis.freeRechecksLeft != null
                ? l10n.checkAgainLeft(analysis.freeRechecksLeft!.clamp(0, 99))
                : l10n.checkAgain),
          );

    final String? status;
    if (open.isEmpty) {
      status = improveByHand ? null : l10n.nothingToFix;
    } else if (left == 0) {
      status = l10n.allFixesAdded(open.length);
    } else {
      status = l10n.fixesProgress(added, open.length, left);
    }

    return Material(
      color: scheme.surface,
      elevation: 8,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (status != null)
                Text(status,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: open.isNotEmpty && left == 0 ? scheme.primary : scheme.onSurface,
                    )),
              if (open.isNotEmpty) ...[
                const SizedBox(height: 8),
                Row(children: [
                  for (var i = 0; i < open.length; i++) ...[
                    if (i > 0) const SizedBox(width: 6),
                    Expanded(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        height: 5,
                        decoration: BoxDecoration(
                          color: i < added ? scheme.primary : scheme.outlineVariant,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ],
                ]),
              ],
              if (status != null) const SizedBox(height: 12),
              if (open.isNotEmpty && left > 0)
                Row(children: [
                  Expanded(child: OutlinedButton(onPressed: goBack, child: back)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _goTo(_nextFix(analysis)),
                      icon: const Icon(Icons.arrow_downward_rounded, size: 18),
                      label: Text(l10n.nextFix),
                    ),
                  ),
                ])
              else ...[
                FilledButton(onPressed: goBack, child: back),
                const SizedBox(height: 8),
                checkAgain,
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRunPrompt(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.analytics_outlined, size: 72, color: Theme.of(context).colorScheme.onSurfaceVariant),
            const SizedBox(height: 16),
            Text(
              context.l10n.noAnalysisTitle,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.noAnalysisMessage,
              textAlign: TextAlign.center,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 24),
            OutlinedButton(
              onPressed: () => context.pop(),
              child: Text(context.l10n.backToJob),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError(BuildContext context, PreApplyError state) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              state.isSubscriptionRequired ? Icons.lock_outline : Icons.error_outline,
              size: 64,
              color: state.isSubscriptionRequired ? AppTheme.primaryColor : Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              state.isSubscriptionRequired ? context.l10n.analysisNotOn : context.l10n.analysisFailed,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              state.isSubscriptionRequired ? context.l10n.analysisNotSwitchedOn : state.message,
              textAlign: TextAlign.center,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 24),
            if (state.isSubscriptionRequired)
              FilledButton(onPressed: _unlock, child: Text(context.l10n.unlockAnalysis))
            else
              ElevatedButton(
                onPressed: () => context.read<PreApplyBloc>().add(
                      RunAnalysisEvent(jobSlug: jobSlug),
                    ),
                child: Text(context.l10n.retry),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildResults(BuildContext context, PreApplyAnalysis analysis, {bool recheckLocked = false}) {
    final reasoning = analysis.shortlistReasoning.trim();
    final summary = analysis.screeningSummary.trim();
    // The server lists each fix both as a weakness and as a tip; show every line once.
    final improvements = uniqueLines([...analysis.cons, ...analysis.improvementTips]);
    _syncAdded(analysis);
    final open = _openFixes(analysis);
    final lockedCount = analysis.fixes.length - open.length;
    final addedCount = open.where((f) => _added.contains(f.id)).length;
    final scheme = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // One score, one sentence
          if (recheckLocked) _RechecksUsedUp(onBuy: _unlock),
          _ScoreCard(analysis: analysis, expectedGain: _expectedGain),
          if (analysis.analyzedAt != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
              child: Text(
                context.l10n.analysisCheckedOn(
                  '${MaterialLocalizations.of(context).formatMediumDate(analysis.analyzedAt!)}, '
                  '${MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(analysis.analyzedAt!))}',
                ),
                style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 13),
              ),
            ),
          if (analysis.previousScore != null && analysis.previousScore != analysis.score)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
              child: Text(
                context.l10n.scoreWas(analysis.previousScore!),
                style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
            ),
          if (reasoning.isNotEmpty || (summary.isNotEmpty && summary != reasoning)) ...[
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(reasoning.isNotEmpty ? reasoning : summary, style: const TextStyle(height: 1.4)),
            ),
          ],
          const SizedBox(height: 16),

          // Strengths
          if (analysis.pros.isNotEmpty) ...[
            _InfoCard(
              icon: Icons.thumb_up_outlined,
              title: context.l10n.strengths,
              child: Column(
                children: analysis.pros.map((p) => _BulletPoint(p, color: Colors.green.shade700)).toList(),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // The fixes, ready to use (the website's "Use this"); older results only have the list below.
          if (analysis.fixes.isNotEmpty) ...[
            Padding(
              key: _fixesKey,
              padding: const EdgeInsets.fromLTRB(4, 4, 4, 4),
              child: Row(children: [
                Expanded(
                  child: Text(context.l10n.fixesTitle,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                ),
                if (open.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: addedCount == open.length ? scheme.primary : scheme.primary.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      addedCount == open.length ? '$addedCount / ${open.length} ✓' : '$addedCount / ${open.length}',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: addedCount == open.length ? scheme.onPrimary : scheme.primary,
                      ),
                    ),
                  ),
              ]),
            ),
            if (lockedCount > 0)
              _PreviewLine(count: lockedCount, onUnlock: _unlock)
            else
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
                child: Text(context.l10n.fixesIntro, style: TextStyle(color: scheme.onSurfaceVariant)),
              ),
            for (final (i, fix) in open.indexed)
              KeyedSubtree(
                key: _fixKeys.putIfAbsent(fix.id, GlobalKey.new),
                child: FixCard(
                  onUnlock: _unlock,
                  fix: fix,
                  number: i + 1,
                  highlighted: _highlighted == fix.id && !_added.contains(fix.id),
                  jobSlug: jobSlug,
                  jobTitle: jobTitle,
                  handlers: handlers,
                  onApplied: (f) => _onFixAdded(analysis, f),
                ),
              ),
            if (lockedCount > 0) _LockedFixesCard(count: lockedCount, onUnlock: _unlock),
            const SizedBox(height: 8),
          ],

          // Requirements not met: one honest sentence each, for the cover letter
          if (analysis.cantFix.isNotEmpty) ...[
            _InfoCard(
              icon: Icons.info_outline,
              title: context.l10n.gapsTitle,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final gap in analysis.cantFix) _GapTile(gap: gap, handlers: handlers),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // What to improve, each with a way to act on it
          if (analysis.fixes.isEmpty && improvements.isNotEmpty) ...[
            _InfoCard(
              icon: Icons.build_circle_outlined,
              title: context.l10n.toImprove,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ...improvements.map((t) {
                    final isCoverLetter = t.toLowerCase().contains('cover letter');
                    return _BulletPoint(
                      t,
                      color: AppTheme.warningText,
                      actionLabel: isCoverLetter ? context.l10n.writeItForMe : null,
                      onAction: isCoverLetter ? () => Navigator.of(context).pop(PreApplyAction.writeCoverLetter) : null,
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Keywords
          if (analysis.matchedKeywords.isNotEmpty) ...[
            _InfoCard(
              icon: Icons.check_circle_outline,
              title: context.l10n.matchedKeywords,
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                children: analysis.matchedKeywords.map((kw) => _KeywordChip(kw, matched: true)).toList(),
              ),
            ),
            const SizedBox(height: 16),
          ],
          if (analysis.missingKeywords.isNotEmpty) ...[
            _InfoCard(
              icon: Icons.highlight_off,
              title: context.l10n.missingKeywords,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Said before the chips, so it is read before tapping one
                  Text(
                    context.l10n.keywordTapHint,
                    style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: analysis.missingKeywords
                        .map((kw) => _MissingKeywordChip(kw, choice: _keywords[kw], onTap: () => _onKeyword(kw)))
                        .toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

/// What the analysis screen asks the apply form to do when it closes.
enum PreApplyAction { writeCoverLetter }

class _ScoreCard extends StatelessWidget {
  final PreApplyAnalysis analysis;

  /// Points the fixes applied since the check are expected to add.
  final int expectedGain;
  const _ScoreCard({required this.analysis, this.expectedGain = 0});

  @override
  Widget build(BuildContext context) {
    final color = analysis.scoreColor;
    final textColor = analysis.scoreTextColor;
    final target = (analysis.score + expectedGain).clamp(0, 100);
    // Counts up to the expected score as fixes are applied.
    return TweenAnimationBuilder<double>(
      tween: Tween(end: target.toDouble()),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, shown, _) => _card(context, shown.round(), color, textColor),
    );
  }

  Widget _card(BuildContext context, int shown, Color color, Color textColor) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            SizedBox(
              width: 80,
              height: 80,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: shown / 100,
                    backgroundColor: Theme.of(context).colorScheme.outlineVariant,
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                    strokeWidth: 8,
                  ),
                  Center(
                    child: Text(
                      '$shown',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('$shown/100', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  if (expectedGain > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Row(children: [
                        Icon(Icons.auto_awesome, size: 16, color: scheme.primary),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(context.l10n.scoreExpected(expectedGain),
                              style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w600, fontSize: 13)),
                        ),
                      ]),
                    ),
                  const SizedBox(height: 4),
                  Text(
                    context.l10n.shortlistChance(localizedLikelihood(context.l10n, analysis.shortlistLikelihood)),
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// What was done with a missing keyword.
enum _KeywordChoice { skill, letter, notMine }

/// A keyword from the advert the CV does not show: tap to deal with it.
class _MissingKeywordChip extends StatelessWidget {
  final String keyword;
  final _KeywordChoice? choice;
  final VoidCallback onTap;

  const _MissingKeywordChip(this.keyword, {required this.choice, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final done = choice == _KeywordChoice.skill || choice == _KeywordChoice.letter;
    final dismissed = choice == _KeywordChoice.notMine;
    return ActionChip(
      onPressed: choice == null ? onTap : null,
      avatar: Icon(
        done ? Icons.check_circle : (dismissed ? Icons.remove_circle_outline : Icons.add_circle_outline),
        size: 18,
        color: done ? scheme.primary : scheme.onSurfaceVariant,
      ),
      label: Text(
        keyword,
        style: TextStyle(decoration: dismissed ? TextDecoration.lineThrough : null),
      ),
    );
  }
}

/// What to do about one missing keyword: only what is true.
class _KeywordSheet extends StatelessWidget {
  final String keyword;
  final bool canMention;

  const _KeywordSheet({required this.keyword, required this.canMention});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(keyword, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(l10n.keywordSheetWhy,
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () => Navigator.of(context).pop(_KeywordChoice.skill),
              icon: const Icon(Icons.add),
              label: Text(l10n.keywordAddSkill(keyword)),
            ),
            if (canMention) ...[
              const SizedBox(height: 8),
              FilledButton.tonalIcon(
                onPressed: () => Navigator.of(context).pop(_KeywordChoice.letter),
                icon: const Icon(Icons.chat_bubble_outline_rounded),
                label: Text(l10n.keywordMentionInLetter),
              ),
            ],
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(_KeywordChoice.notMine),
              child: Text(l10n.keywordDontHave),
            ),
          ],
        ),
      ),
    );
  }
}

/// The free re-checks for this job are used up: the last analysis stays, with buying again.
class _RechecksUsedUp extends StatelessWidget {
  final VoidCallback onBuy;

  const _RechecksUsedUp({required this.onBuy});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: scheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(Icons.lock_clock_outlined, color: scheme.onSecondaryContainer),
              const SizedBox(width: 10),
              Expanded(child: Text(l10n.rechecksUsedUp, style: TextStyle(color: scheme.onSecondaryContainer))),
            ]),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(onPressed: onBuy, child: Text(l10n.buyAnalysisAgain)),
            ),
          ],
        ),
      ),
    );
  }
}

/// A free preview, said quietly under the heading: how many fixes are locked, and Unlock.
class _PreviewLine extends StatelessWidget {
  final int count;
  final VoidCallback onUnlock;

  const _PreviewLine({required this.count, required this.onUnlock});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 0, 6),
      child: Row(children: [
        Icon(Icons.lock_outline, size: 16, color: scheme.onSurfaceVariant),
        const SizedBox(width: 6),
        Expanded(
          child: Text(context.l10n.previewLockedLine(count),
              style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13)),
        ),
        TextButton(onPressed: onUnlock, child: Text(context.l10n.unlockShort)),
      ]),
    );
  }
}

/// At the end of the list: the fixes the full analysis would open. Not counted in the progress.
class _LockedFixesCard extends StatelessWidget {
  final int count;
  final VoidCallback onUnlock;

  const _LockedFixesCard({required this.count, required this.onUnlock});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outlineVariant, width: 1.2),
      ),
      child: Row(children: [
        Icon(Icons.lock_outline, color: scheme.onSurfaceVariant),
        const SizedBox(width: 12),
        Expanded(child: Text(context.l10n.lockedFixesCard(count))),
        TextButton(onPressed: onUnlock, child: Text(context.l10n.unlockShort)),
      ]),
    );
  }
}

/// A requirement not met, with the honest sentence the analysis wrote for the cover letter.
class _GapTile extends StatefulWidget {
  final AnalysisGap gap;
  final AnalysisHandlers handlers;

  const _GapTile({required this.gap, required this.handlers});

  @override
  State<_GapTile> createState() => _GapTileState();
}

class _GapTileState extends State<_GapTile> {
  bool _added = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final sentence = widget.gap.howToHandle.trim();
    final canAdd = sentence.isNotEmpty && widget.handlers.onCoverLetterFix != null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.gap.gap, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
          if (sentence.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text('“$sentence”',
                  style: theme.textTheme.bodySmall
                      ?.copyWith(fontStyle: FontStyle.italic, color: theme.colorScheme.onSurfaceVariant)),
            ),
          if (canAdd)
            TextButton.icon(
              style: TextButton.styleFrom(padding: EdgeInsets.zero, alignment: Alignment.centerLeft),
              onPressed: _added
                  ? null
                  : () {
                      widget.handlers.onCoverLetterFix!('', sentence);
                      setState(() => _added = true);
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.fixAddedToApplication)));
                    },
              icon: Icon(_added ? Icons.check : Icons.add, size: 18),
              label: Text(_added ? l10n.fixApplied : l10n.gapAddToLetter),
            ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget child;
  const _InfoCard({required this.icon, required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: AppTheme.primaryColor),
                const SizedBox(width: 8),
                Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _BulletPoint extends StatelessWidget {
  final String text;
  final Color color;
  final String? actionLabel;
  final VoidCallback? onAction;
  const _BulletPoint(this.text, {required this.color, this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.circle, size: 8, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(text, style: const TextStyle(fontSize: 14, height: 1.35)),
                if (actionLabel != null && onAction != null)
                  TextButton(
                    onPressed: onAction,
                    style: TextButton.styleFrom(
                        padding: EdgeInsets.zero, minimumSize: const Size(0, 36), alignment: Alignment.centerLeft),
                    child: Text(actionLabel!),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _KeywordChip extends StatelessWidget {
  final String keyword;
  final bool matched;
  const _KeywordChip(this.keyword, {required this.matched});

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(keyword, style: const TextStyle(fontSize: 12)),
      backgroundColor: matched ? Colors.green.withValues(alpha: 0.1) : Colors.red.withValues(alpha: 0.1),
      side: BorderSide(
        color: matched ? Colors.green.shade300 : Colors.red.shade300,
      ),
      padding: EdgeInsets.zero,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
    );
  }
}

/// "High", "Medium" or "Low" (as the server words them) in the app's language.
String localizedLikelihood(AppLocalizations l10n, String value) {
  switch (value.trim().toLowerCase()) {
    case 'high':
      return l10n.likelihoodHigh;
    case 'medium':
      return l10n.likelihoodMedium;
    case 'low':
      return l10n.likelihoodLow;
    default:
      return value;
  }
}

/// The lines in order, without repeats (ignoring case and surrounding spaces) or blanks.
List<String> uniqueLines(Iterable<String> lines) {
  final seen = <String>{};
  return [
    for (final line in lines)
      if (line.trim().isNotEmpty && seen.add(line.trim().toLowerCase())) line,
  ];
}
