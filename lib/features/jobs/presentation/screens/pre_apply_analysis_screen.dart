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

  /// The application's cover letter and answers as they are now, for "Check again".
  final String? Function()? coverLetter;
  final Map<String, dynamic>? Function()? screeningResponses;

  const AnalysisHandlers({
    this.onCoverLetterFix,
    this.onScreeningFix,
    this.onCvFixed,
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
              child: Text(context.l10n.fixesTitle,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
              child: Text(context.l10n.fixesIntro,
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
            ),
            if (analysis.locked) _PreviewBanner(onUnlock: _unlock),
            for (final fix in analysis.fixes)
              FixCard(
                onUnlock: _unlock,
                fix: fix,
                jobSlug: jobSlug,
                jobTitle: jobTitle,
                handlers: handlers,
                onApplied: (f) => setState(() => _gains[f.id] = f.impact ?? 0),
              ),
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
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: analysis.missingKeywords
                        .map((kw) => _MissingKeywordChip(kw, choice: _keywords[kw], onTap: () => _onKeyword(kw)))
                        .toList(),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    context.l10n.keywordTapHint,
                    style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          const SizedBox(height: 8),
          // Improve with the AI's fixes above, or go back and change things by hand.
          if (analysis.fixes.isNotEmpty) ...[
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  final target = _fixesKey.currentContext;
                  if (target != null) {
                    Scrollable.ensureVisible(target,
                        duration: const Duration(milliseconds: 400), curve: Curves.easeOut);
                  }
                },
                icon: const Icon(Icons.auto_fix_high_rounded),
                label: Text(context.l10n.fixWithAi),
              ),
            ),
            const SizedBox(height: 8),
          ],
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(analysis.fixes.isNotEmpty ? context.l10n.editMyself : context.l10n.improveMyApplication),
            ),
          ),
          const SizedBox(height: 4),
          // See the score move after fixing things
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              onPressed: () {
                setState(_gains.clear);
                context.read<PreApplyBloc>().add(recheck());
              },
              icon: const Icon(Icons.refresh_rounded),
              label: Text(!analysis.unlimitedRechecks && analysis.freeRechecksLeft != null
                  ? context.l10n.checkAgainLeft(analysis.freeRechecksLeft!.clamp(0, 99))
                  : context.l10n.checkAgain),
            ),
          ),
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

/// A free preview: one fix is open; the rest unlock with the full analysis.
class _PreviewBanner extends StatelessWidget {
  final VoidCallback onUnlock;

  const _PreviewBanner({required this.onUnlock});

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
              Icon(Icons.lock_open_rounded, color: scheme.onSecondaryContainer),
              const SizedBox(width: 10),
              Expanded(child: Text(l10n.analysisPreviewBanner, style: TextStyle(color: scheme.onSecondaryContainer))),
            ]),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(onPressed: onUnlock, child: Text(l10n.unlockAnalysis)),
            ),
          ],
        ),
      ),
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
