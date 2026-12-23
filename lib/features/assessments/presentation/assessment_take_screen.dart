import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/di/injection_container.dart' as di;
import '../../../core/l10n/locale_controller.dart';
import '../domain/assessment.dart';
import 'assessment_take_cubit.dart';

/// One assessment: its instructions, the timed test, and the result.
class AssessmentTakeScreen extends StatelessWidget {
  final String token;
  const AssessmentTakeScreen({super.key, required this.token});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AssessmentTakeCubit(di.sl(), token)..load(),
      child: const _TakeView(),
    );
  }
}

class _TakeView extends StatefulWidget {
  const _TakeView();

  @override
  State<_TakeView> createState() => _TakeViewState();
}

class _TakeViewState extends State<_TakeView> with WidgetsBindingObserver {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final cubit = context.read<AssessmentTakeCubit>();
      cubit.checkTime();
      // Redraw the clock.
      if (cubit.state.phase == TakePhase.taking) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Only really leaving counts (not a notification shade or a system dialog, which are "inactive").
    if (state == AppLifecycleState.paused) {
      final cubit = context.read<AssessmentTakeCubit>();
      cubit.flush();
      cubit.reportLeaving();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AssessmentTakeCubit, TakeState>(
      builder: (context, state) => switch (state.phase) {
        TakePhase.loading => const Scaffold(body: Center(child: CircularProgressIndicator())),
        TakePhase.failed => Scaffold(
            appBar: AppBar(),
            body: Center(
              child: ElevatedButton(onPressed: () => context.read<AssessmentTakeCubit>().load(), child: Text(context.l10n.retry)),
            ),
          ),
        TakePhase.intro || TakePhase.starting => _Intro(state: state),
        TakePhase.taking => _Taking(state: state),
        TakePhase.submitting => _Submitting(state: state),
        TakePhase.done => _Done(state: state),
      },
    );
  }
}

class _Intro extends StatelessWidget {
  final TakeState state;
  const _Intro({required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final invite = state.invite!;
    final scheme = Theme.of(context).colorScheme;
    final starting = state.phase == TakePhase.starting;
    final resuming = invite.status == AssessmentStatus.inProgress;
    final expires = invite.expiresAt;

    Widget rule(IconData icon, String text) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 20, color: scheme.primary),
              const SizedBox(width: 12),
              Expanded(child: Text(text, style: const TextStyle(height: 1.4))),
            ],
          ),
        );

    return Scaffold(
      appBar: AppBar(title: Text(invite.title, overflow: TextOverflow.ellipsis)),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text([invite.jobTitle, invite.companyName].where((p) => p.isNotEmpty).join(' · '),
                      style: TextStyle(color: scheme.onSurfaceVariant)),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Chip(avatar: const Icon(Icons.timer_outlined, size: 18), label: Text(l10n.assessmentMinutes(invite.timeLimitMinutes))),
                      Chip(avatar: const Icon(Icons.help_outline, size: 18), label: Text(l10n.assessmentQuestionsCount(invite.questionCount))),
                      if ((invite.passScore ?? 0) > 0)
                        Chip(avatar: const Icon(Icons.flag_outlined, size: 18), label: Text(l10n.assessmentPassMark(invite.passScore!))),
                    ],
                  ),
                  if (expires != null && !resuming) ...[
                    const SizedBox(height: 12),
                    Text(l10n.assessmentDueBy(DateFormat.yMMMd(Localizations.localeOf(context).toString()).format(expires)),
                        style: TextStyle(color: scheme.onSurfaceVariant)),
                  ],
                  if (invite.instructions != null) ...[
                    const SizedBox(height: 24),
                    Text(l10n.assessmentInstructionsTitle, style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: 8),
                    Text(invite.instructions!, style: const TextStyle(height: 1.5)),
                  ],
                  const SizedBox(height: 24),
                  Text(l10n.assessmentRulesTitle, style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 12),
                  rule(Icons.timer_outlined, l10n.assessmentRuleTimer),
                  rule(Icons.visibility_outlined, l10n.assessmentRuleLeave),
                  rule(Icons.save_outlined, l10n.assessmentRuleSaved),
                  if (state.error) Text(l10n.assessmentStartFailed, style: TextStyle(color: scheme.error)),
                ],
              ),
            ),
            if (invite.canTake())
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: starting ? null : () => context.read<AssessmentTakeCubit>().begin(),
                    style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
                    child: starting
                        ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2))
                        : Text(resuming ? l10n.assessmentContinue : l10n.assessmentStart),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Taking extends StatefulWidget {
  final TakeState state;
  const _Taking({required this.state});

  @override
  State<_Taking> createState() => _TakingState();
}

class _TakingState extends State<_Taking> {
  final _text = TextEditingController();
  int? _boundQuestion;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _confirmSubmit() async {
    final l10n = context.l10n;
    final state = widget.state;
    final total = state.attempt!.questions.length;
    final missing = state.missingRequired;

    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.assessmentSubmitTitle),
        content: Text([
          l10n.assessmentSubmitAnswered(state.answeredCount, total),
          if (missing > 0) l10n.assessmentSubmitMissing(missing),
        ].join('\n\n')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.assessmentKeepGoing)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.assessmentSubmit)),
        ],
      ),
    );
    if (yes == true && mounted) context.read<AssessmentTakeCubit>().submit();
  }

  Future<void> _confirmLeave() async {
    final l10n = context.l10n;
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.assessmentLeaveTitle),
        content: Text(l10n.assessmentLeaveMessage),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.assessmentKeepGoing)),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.assessmentLeave)),
        ],
      ),
    );
    if (leave == true && mounted) {
      final cubit = context.read<AssessmentTakeCubit>();
      await cubit.flush();
      cubit.reportLeaving();
      if (mounted) context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<AssessmentTakeCubit>();
    final state = widget.state;
    final attempt = state.attempt!;
    final q = state.question!;
    final scheme = Theme.of(context).colorScheme;
    final left = cubit.secondsLeft;
    final last = state.index == attempt.questions.length - 1;

    // A written answer's field follows the question shown.
    if (_boundQuestion != q.id) {
      _boundQuestion = q.id;
      _text.text = state.answers[q.id]?.text ?? '';
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave();
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text(attempt.title, overflow: TextOverflow.ellipsis),
          actions: [
            Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: left <= 60 ? scheme.errorContainer : scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.timer_outlined, size: 16, color: left <= 60 ? scheme.error : null),
                  const SizedBox(width: 6),
                  Text(formatClock(left),
                      style: TextStyle(fontWeight: FontWeight.w700, fontFeatures: const [FontFeature.tabularFigures()], color: left <= 60 ? scheme.error : null)),
                ],
              ),
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(4),
            child: LinearProgressIndicator(value: (state.index + 1) / attempt.questions.length),
          ),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Row(
                      children: [
                        Text(l10n.assessmentQuestionOf(state.index + 1, attempt.questions.length),
                            style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13)),
                        const Spacer(),
                        if (q.required) Text(l10n.assessmentRequired, style: TextStyle(color: scheme.error, fontSize: 12)),
                        if (q.points > 0) ...[
                          const SizedBox(width: 12),
                          Text(l10n.assessmentPoints(q.points), style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12)),
                        ],
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(q.text, style: Theme.of(context).textTheme.titleMedium?.copyWith(height: 1.4)),
                    const SizedBox(height: 20),
                    if (q.type == QuestionType.multipleChoice)
                      for (final option in q.options)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _OptionTile(
                            text: option.text,
                            selected: state.answers[q.id]?.optionId == option.id,
                            onTap: () => cubit.choose(q.id, option.id),
                          ),
                        )
                    else if (q.type == QuestionType.shortAnswer)
                      TextField(
                        controller: _text,
                        minLines: 5,
                        maxLines: 12,
                        maxLength: 5000,
                        textCapitalization: TextCapitalization.sentences,
                        onChanged: (v) => cubit.write(q.id, v),
                        decoration: InputDecoration(border: const OutlineInputBorder(), hintText: l10n.assessmentTypeAnswer),
                      )
                    else
                      Text(l10n.assessmentFileNotSupported, style: TextStyle(color: scheme.onSurfaceVariant)),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: state.index == 0 ? null : () => cubit.goTo(state.index - 1),
                        style: OutlinedButton.styleFrom(minimumSize: const Size(0, 52)),
                        child: Text(l10n.assessmentPrevious),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: last ? _confirmSubmit : () => cubit.goTo(state.index + 1),
                        style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
                        child: Text(last ? l10n.assessmentSubmit : l10n.assessmentNext),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  final String text;
  final bool selected;
  final VoidCallback onTap;
  const _OptionTile({required this.text, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: selected ? scheme.primaryContainer : scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: selected ? scheme.primary : scheme.outlineVariant, width: selected ? 2 : 1),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(selected ? Icons.radio_button_checked : Icons.radio_button_unchecked, color: selected ? scheme.primary : scheme.outline),
              const SizedBox(width: 12),
              Expanded(child: Text(text, style: const TextStyle(fontSize: 15, height: 1.3))),
            ],
          ),
        ),
      ),
    );
  }
}

class _Submitting extends StatelessWidget {
  final TakeState state;
  const _Submitting({required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!state.error) ...[
                const CircularProgressIndicator(),
                const SizedBox(height: 24),
                Text(l10n.assessmentSubmitting),
              ] else ...[
                Text(l10n.assessmentSubmitFailed, textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                const SizedBox(height: 16),
                FilledButton(onPressed: () => context.read<AssessmentTakeCubit>().submit(), child: Text(l10n.retry)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Done extends StatelessWidget {
  final TakeState state;
  const _Done({required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final result = state.result;
    final percent = result?.scorePercent;

    final message = state.leftTooOften
        ? l10n.assessmentEndedLeaving
        : (result?.endedByServer ?? false)
            ? l10n.assessmentTimeUp
            : l10n.assessmentSubmittedMessage;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(Icons.check_circle_outline, size: 64, color: scheme.primary),
              const SizedBox(height: 20),
              Text(l10n.assessmentSubmittedTitle, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(message, textAlign: TextAlign.center, style: TextStyle(color: scheme.onSurfaceVariant)),
              // Multiple choice is marked at once; written answers wait for the employer, and until
              // then a percentage would count them as zero.
              if (result != null && result.mcqTotal > 0) ...[
                const SizedBox(height: 20),
                Text(l10n.assessmentMcqResult(result.mcqCorrect, result.mcqTotal),
                    textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
              ],
              if (result != null && result.pendingReview) ...[
                const SizedBox(height: 12),
                Text(l10n.assessmentAwaitingMarking,
                    textAlign: TextAlign.center, style: TextStyle(color: scheme.onSurfaceVariant, height: 1.4)),
              ] else if (percent != null) ...[
                const SizedBox(height: 12),
                Text(l10n.assessmentScore(percent), textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
                if (result?.passed != null)
                  Text(result!.passed! ? l10n.assessmentPassed : l10n.assessmentNotPassed,
                      textAlign: TextAlign.center, style: TextStyle(color: result.passed! ? scheme.primary : scheme.error)),
              ],
              const SizedBox(height: 28),
              FilledButton(
                onPressed: () => context.pop(),
                style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
                child: Text(l10n.assessmentBackToList),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
