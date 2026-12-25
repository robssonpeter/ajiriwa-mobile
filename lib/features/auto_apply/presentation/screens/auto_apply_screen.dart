import '../../data/datasources/auto_apply_data_source.dart';
import 'package:intl/intl.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/l10n/time_ago.dart';
import '../../../../core/l10n/locale_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/unsaved_changes_guard.dart';
import '../../domain/entities/auto_apply_status.dart';
import '../../domain/entities/match_style.dart';
import '../widgets/role_picker_sheet.dart';
import '../../../assistant/presentation/assistant_screen.dart';
import '../bloc/auto_apply_bloc.dart';
import '../bloc/auto_apply_event.dart';
import '../bloc/auto_apply_state.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../payments/presentation/upgrade_access.dart';

class AutoApplyScreen extends StatelessWidget {
  const AutoApplyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AutoApplyBloc>()..add(LoadAutoApplyEvent()),
      child: const _AutoApplyView(),
    );
  }
}

class _AutoApplyView extends StatefulWidget {
  const _AutoApplyView();

  @override
  State<_AutoApplyView> createState() => _AutoApplyViewState();
}

/// A short walkthrough of the screen (after the first switch-on, or from the help button): it
/// scrolls to each part, outlines it, says what it is, and can hand that question to the assistant.
class _AutoApplyViewState extends State<_AutoApplyView> {
  final _targets = List.generate(4, (_) => GlobalKey());
  int? _tour;

  void _startTour() => _showStep(0);

  Future<void> _showStep(int? step) async {
    setState(() => _tour = step);
    if (step == null) return;
    await Future<void>.delayed(const Duration(milliseconds: 60));
    final target = _targets[step].currentContext;
    if (target != null && target.mounted) {
      await Scrollable.ensureVisible(target,
          alignment: 0.12, duration: const Duration(milliseconds: 380), curve: Curves.easeInOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final steps = [
      (l10n.aaTour1Title, l10n.aaTour1Text, l10n.aaTour1Ask),
      (l10n.aaTour2Title, l10n.aaTour2Text, l10n.aaTour2Ask),
      (l10n.aaTour3Title, l10n.aaTour3Text, l10n.aaTour3Ask),
      (l10n.aaTour4Title, l10n.aaTour4Text, l10n.aaTour4Ask),
    ];
    final enabled = switch (context.watch<AutoApplyBloc>().state) {
      AutoApplyLoaded(:final status) => status.config.enabled,
      _ => false,
    };
    return Scaffold(
      appBar: AppBar(title: const Text('Auto-Apply'), actions: [
        if (enabled)
          IconButton(
            tooltip: l10n.aaShowAround,
            icon: const Icon(Icons.help_outline_rounded),
            onPressed: _tour == null ? _startTour : null,
          ),
      ]),
      body: Stack(children: [
        Positioned.fill(child: BlocConsumer<AutoApplyBloc, AutoApplyState>(
        listener: (context, state) {
          if (state is AutoApplyLoaded && state.error != null) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(state.error!)));
          }
        },
        builder: (context, state) => ContentReveal(
          ready: !(state is AutoApplyLoading || state is AutoApplyInitial),
          child: Builder(builder: (context) {
          if (state is AutoApplyLoading || state is AutoApplyInitial) {
            return const Center(child: AppLoader());
          }
          if (state is AutoApplyError) {
            return _ErrorView(
              message: state.message,
              onRetry: () => context.read<AutoApplyBloc>().add(LoadAutoApplyEvent()),
            );
          }
          final loaded = state as AutoApplyLoaded;
          return RefreshIndicator(
            onRefresh: () async {
              context.read<AutoApplyBloc>().add(LoadAutoApplyEvent());
              // An unchanged result emits no new state, so don't wait on the stream.
              await Future<void>.delayed(const Duration(milliseconds: 800));
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                _TourTarget(
                  key: _targets[0],
                  active: _tour == 0,
                  child: _StatusCard(status: loaded.status, saving: loaded.saving, onSetUp: _startTour),
                ),
                const SizedBox(height: 12),
                if (!loaded.status.canAutoApply && !loaded.status.config.enabled) ...[
                  // Not available for this account: nothing to set up, so keep the preferences
                  // folded away and read-only rather than inviting minutes of typing that will
                  // never run.
                  Card(
                    child: ExpansionTile(
                      shape: const Border(),
                      collapsedShape: const Border(),
                      leading: const Icon(Icons.lock_outline_rounded),
                      title: Text(context.l10n.preferences),
                      subtitle: Text(context.l10n.aaPreferencesLocked),
                      children: [
                        IgnorePointer(
                          child: Opacity(
                            opacity: 0.5,
                            child: _SettingsCard(status: loaded.status, saving: true),
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  _StatsRow(stats: loaded.status.stats),
                  const SizedBox(height: 20),
                  // What it will do next, then what it has done day by day.
                  if (loaded.status.config.enabled) ...[
                    _TourTarget(key: _targets[1], active: _tour == 1, child: _UpNext(status: loaded.status)),
                    const SizedBox(height: 20),
                  ],
                  _TourTarget(key: _targets[2], active: _tour == 2, child: _Activity(status: loaded.status)),
                  const SizedBox(height: 20),
                  _TourTarget(
                    key: _targets[3],
                    active: _tour == 3,
                    child: _SettingsCard(status: loaded.status, saving: loaded.saving),
                  ),
                  // Room to scroll the last part above the walkthrough card.
                  if (_tour != null) const SizedBox(height: 260),
                ],
              ],
            ),
          );
        })),
        )),
        if (_tour != null)
          Positioned(
            left: 12,
            right: 12,
            bottom: 12,
            child: SafeArea(
              top: false,
              child: _TourCard(
                index: _tour!,
                count: steps.length,
                title: steps[_tour!].$1,
                text: steps[_tour!].$2,
                onAsk: () => AssistantScreen.open(context, location: '/auto-apply', firstMessage: steps[_tour!].$3),
                onBack: _tour! > 0 ? () => _showStep(_tour! - 1) : null,
                onNext: () => _showStep(_tour! + 1 < steps.length ? _tour! + 1 : null),
                onClose: () => _showStep(null),
              ),
            ),
          ),
      ]),
    );
  }
}

/// Outlines a part of the screen while the walkthrough is on it.
class _TourTarget extends StatelessWidget {
  final bool active;
  final Widget child;

  const _TourTarget({super.key, required this.active, required this.child});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: EdgeInsets.all(active ? 4 : 0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: active ? scheme.primary : Colors.transparent, width: 2),
        boxShadow: active ? [BoxShadow(color: scheme.primary.withValues(alpha: 0.3), blurRadius: 18)] : const [],
      ),
      child: child,
    );
  }
}

/// The walkthrough's card: what this part is, with "Ask about this" for anything it doesn't answer.
class _TourCard extends StatelessWidget {
  final int index;
  final int count;
  final String title;
  final String text;
  final VoidCallback onAsk;
  final VoidCallback? onBack;
  final VoidCallback onNext;
  final VoidCallback onClose;

  const _TourCard({
    required this.index,
    required this.count,
    required this.title,
    required this.text,
    required this.onAsk,
    required this.onBack,
    required this.onNext,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final last = index == count - 1;
    return Material(
      elevation: 12,
      color: scheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 12),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Column(
            key: ValueKey(index),
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Text(l10n.aaTourStep(index + 1, count),
                    style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w700)),
                const Spacer(),
                IconButton(tooltip: l10n.aaEndTour, icon: const Icon(Icons.close_rounded), onPressed: onClose),
              ]),
              Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Padding(padding: const EdgeInsets.only(right: 8), child: Text(text)),
              const SizedBox(height: 8),
              Row(children: [
                TextButton.icon(onPressed: onAsk, icon: const Icon(Icons.forum_outlined, size: 18), label: Text(l10n.aaAskAbout)),
                const Spacer(),
                if (onBack != null) TextButton(onPressed: onBack, child: Text(l10n.cvaBack)),
                const SizedBox(width: 4),
                FilledButton(onPressed: onNext, child: Text(last ? l10n.done : l10n.next)),
                const SizedBox(width: 8),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusCard extends StatefulWidget {
  final AutoApplyStatus status;
  final bool saving;

  /// After the first-time setup: start the walkthrough.
  final VoidCallback? onSetUp;

  const _StatusCard({required this.status, required this.saving, this.onSetUp});

  @override
  State<_StatusCard> createState() => _StatusCardState();
}

class _StatusCardState extends State<_StatusCard> {
  /// The locked switch flicks on for a moment before the explanation opens (it just refused).
  bool _flick = false;

  AutoApplyStatus get status => widget.status;

  Future<void> _toggle(BuildContext context, bool value) async {
    final bloc = context.read<AutoApplyBloc>();

    // First activation goes through the short setup (roles + match style), like the web.
    if (value && (!status.setupCompleted || _forceSetup)) {
      final patch = await showModalBottomSheet<AutoApplyPatch>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => _ActivationSheet(initial: status.config),
      );
      if (patch == null) return;
      bloc.add(UpdateAutoApplySettingsEvent(patch));
      // Show them around once it's on (the next round and the queue are loaded by then).
      await bloc.stream.firstWhere((s) => s is AutoApplyLoaded && !s.saving).timeout(
            const Duration(seconds: 15),
            onTimeout: () => bloc.state,
          );
      if (mounted && bloc.state is AutoApplyLoaded && (bloc.state as AutoApplyLoaded).status.config.enabled) {
        widget.onSetUp?.call();
      }
      return;
    }

    bloc.add(UpdateAutoApplySettingsEvent(AutoApplyPatch(enabled: value)));
  }

  Future<void> _lockedTap() async {
    setState(() => _flick = true);
    await Future<void>.delayed(const Duration(milliseconds: 420));
    if (!mounted) return;
    setState(() => _flick = false);
    await Future<void>.delayed(const Duration(milliseconds: 180));
    if (mounted) await showAutoApplyLockedSheet(context);
  }

  @override
  Widget build(BuildContext context) {
    final config = status.config;
    final locked = !status.canAutoApply && !config.enabled;
    final l10n = context.l10n;
    final next = status.nextRunAt;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (locked) ...[
                  const Icon(Icons.lock_outline_rounded, size: 20),
                  const SizedBox(width: 8),
                ],
                const Expanded(
                  child: Text('Auto-Apply', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
                Switch(
                  value: config.enabled || _flick,
                  // Locked: it tries, slides back, and explains (it used to just not move).
                  onChanged: widget.saving ? null : (locked ? (_) => _lockedTap() : (value) => _toggle(context, value)),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              locked
                  ? l10n.aaComesWithPlan
                  : config.enabled
                      ? l10n.aaOnDescription(config.maxApplicationsPerDay)
                      : l10n.aaOffDescription,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
            if (config.enabled && next != null) ...[
              const SizedBox(height: 10),
              Row(children: [
                Icon(Icons.schedule_rounded, size: 18, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.aaNextRound(DateFormat.Hm(l10n.localeName).format(next), status.remainingToday),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ]),
            ],
            // Not a dead end: the plan that includes Auto-Apply (the dashboard advertises it).
            if (locked) ...[
              const SizedBox(height: 12),
              UpgradeButton(
                inAppLabel: l10n.viewPlans,
                onInApp: () => openAutoApplyPlans(context),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Test builds only (--dart-define=AA_FORCE_SETUP=true): always show the first-time setup.
const _forceSetup = bool.fromEnvironment('AA_FORCE_SETUP');

/// The plans screen showing only the plans that include Auto-Apply.
const autoApplyPlansPath = '${AppRouter.subscriptionPath}?feature=job_autoapply';

/// Opens the plans with Auto-Apply and reloads the screen on the way back (a plan bought there
/// unlocks it; before, it stayed locked until pulled to refresh).
Future<void> openAutoApplyPlans(BuildContext context) async {
  final bloc = context.read<AutoApplyBloc>();
  await context.push(autoApplyPlansPath);
  if (!bloc.isClosed) bloc.add(LoadAutoApplyEvent());
}

/// What Auto-Apply does and where to get it, when someone tries to switch it on without it.
Future<void> showAutoApplyLockedSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheetContext) {
      final l10n = sheetContext.l10n;
      final scheme = Theme.of(sheetContext).colorScheme;
      Widget benefit(IconData icon, String text) => Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: scheme.primary.withValues(alpha: 0.12), shape: BoxShape.circle),
                child: Icon(icon, size: 20, color: scheme.primary),
              ),
              const SizedBox(width: 12),
              Expanded(child: Padding(padding: const EdgeInsets.only(top: 6), child: Text(text))),
            ]),
          );
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(colors: [scheme.primary, const Color(0xFF047857)]),
                    boxShadow: [BoxShadow(color: scheme.primary.withValues(alpha: 0.35), blurRadius: 24)],
                  ),
                  child: const Icon(Icons.auto_awesome, color: Colors.white, size: 34),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(l10n.aaLockedTitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(sheetContext).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
              ),
              const SizedBox(height: 20),
              benefit(Icons.travel_explore_rounded, l10n.aaBenefitMatch),
              benefit(Icons.send_rounded, l10n.aaBenefitApply),
              benefit(Icons.insights_rounded, l10n.aaBenefitTrack),
              const SizedBox(height: 4),
              SizedBox(
                width: double.infinity,
                child: UpgradeButton(
                  inAppLabel: l10n.aaSeePlan,
                  onInApp: () {
                    Navigator.pop(sheetContext);
                    openAutoApplyPlans(context);
                  },
                ),
              ),
              Center(child: TextButton(onPressed: () => Navigator.pop(sheetContext), child: Text(l10n.notNow))),
            ],
          ),
        ),
      );
    },
  );
}

class _StatsRow extends StatelessWidget {
  final AutoApplyStats stats;

  const _StatsRow({required this.stats});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _Stat(label: context.l10n.today, value: stats.appliedToday)),
        const SizedBox(width: 8),
        Expanded(child: _Stat(label: context.l10n.last7Days, value: stats.appliedLast7Days)),
        const SizedBox(width: 8),
        Expanded(child: _Stat(label: context.l10n.total, value: stats.appliedTotal)),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final int value;

  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(
          children: [
            Text('$value',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final AutoApplyStatus status;
  final bool saving;

  const _SettingsCard({required this.status, required this.saving});

  @override
  Widget build(BuildContext context) {
    final config = status.config;
    final bloc = context.read<AutoApplyBloc>();
    void save(AutoApplyPatch patch) => bloc.add(UpdateAutoApplySettingsEvent(patch));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SectionTitle(context.l10n.matchStyle, ask: context.l10n.aaAskMatchStyle),
            const SizedBox(height: 4),
            Text(
              context.l10n.matchStyleQuestion,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 13),
            ),
            const SizedBox(height: 10),
            _MatchStylePicker(
              selected: config.matchStyle,
              onChanged: (style) => save(AutoApplyPatch(matchStyle: style)),
            ),
            const SizedBox(height: 24),
            _SectionTitle(context.l10n.jobPreferences, ask: context.l10n.aaAskPreferences),
            const SizedBox(height: 12),
            _ChipEditor(
              title: context.l10n.jobTitles,
              hint: '',
              rolePicker: true,
              help: context.l10n.leaveEmptyAll,
              values: config.preferredJobTitles,
              onChanged: (v) => save(AutoApplyPatch(preferredJobTitles: v)),
            ),
            const SizedBox(height: 16),
            _ChipEditor(
              title: context.l10n.locations,
              hint: context.l10n.locationExample,
              help: context.l10n.leaveEmptyLocations,
              values: config.preferredLocations,
              onChanged: (v) => save(AutoApplyPatch(preferredLocations: v)),
            ),
            const SizedBox(height: 16),
            _ChipEditor(
              title: context.l10n.industries,
              hint: 'e.g. Technology',
              help: context.l10n.leaveEmptyIndustries,
              values: config.preferredIndustries,
              onChanged: (v) => save(AutoApplyPatch(preferredIndustries: v)),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.l10n.remoteJobsOnly),
              value: config.applyToRemoteOnly,
              onChanged: saving ? null : (v) => save(AutoApplyPatch(applyToRemoteOnly: v)),
            ),
            Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                childrenPadding: EdgeInsets.zero,
                title: Text(context.l10n.filters, style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(context.l10n.filtersSubtitle),
                children: [
                  const SizedBox(height: 8),
                  _ChipEditor(
                    title: context.l10n.excludedCompanies,
                    hint: context.l10n.companyExample,
                    help: context.l10n.weSkipCompanies,
                    values: config.excludedCompanies,
                    onChanged: (v) => save(AutoApplyPatch(excludedCompanies: v)),
                  ),
                  const SizedBox(height: 16),
                  _ChipEditor(
                    title: context.l10n.keywordsInclude,
                    hint: 'e.g. senior',
                    help: context.l10n.onlyApplyContaining,
                    values: config.keywords,
                    onChanged: (v) => save(AutoApplyPatch(keywords: v)),
                  ),
                  const SizedBox(height: 16),
                  _ChipEditor(
                    title: context.l10n.keywordsExclude,
                    hint: 'e.g. internship',
                    help: context.l10n.skipContaining,
                    values: config.excludedKeywords,
                    onChanged: (v) => save(AutoApplyPatch(excludedKeywords: v)),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _SectionTitle(context.l10n.navApplications, ask: context.l10n.aaAskApplications),
            const SizedBox(height: 8),
            _SliderTile(
              label: context.l10n.maxPerDay,
              value: config.maxApplicationsPerDay,
              min: 1,
              max: 20,
              suffix: '',
              onCommit: (v) => save(AutoApplyPatch(maxApplicationsPerDay: v)),
            ),
            if (status.canOptimizeCv)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(context.l10n.tailorCv),
                subtitle: Text(context.l10n.tailorCvHint),
                value: config.optimizeCv,
                onChanged: saving ? null : (v) => save(AutoApplyPatch(optimizeCv: v)),
              ),
            _TextSetting(
              label: context.l10n.coverLetterInstructions,
              hint: context.l10n.coverLetterInstructionsHint,
              value: config.coverLetterInstructions,
              maxLength: 1000,
              onSave: (v) => save(AutoApplyPatch(coverLetterInstructions: v)),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.l10n.sendFollowUp),
              value: config.sendFollowUp,
              onChanged: saving ? null : (v) => save(AutoApplyPatch(sendFollowUp: v)),
            ),
            if (config.sendFollowUp)
              _SliderTile(
                label: context.l10n.followUpAfter,
                value: config.followUpDays,
                min: 1,
                max: 30,
                suffix: ' days',
                onCommit: (v) => save(AutoApplyPatch(followUpDays: v)),
              ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  /// A question for the assistant about this section (the "?" beside the title).
  final String? ask;

  const _SectionTitle(this.text, {this.ask});

  @override
  Widget build(BuildContext context) {
    final title = Text(text, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16));
    if (ask == null) return title;
    return Row(children: [
      Expanded(child: title),
      IconButton(
        tooltip: context.l10n.aaAskAbout,
        visualDensity: VisualDensity.compact,
        icon: Icon(Icons.help_outline_rounded, size: 20, color: Theme.of(context).colorScheme.primary),
        onPressed: () => AssistantScreen.open(context, location: '/auto-apply', firstMessage: ask),
      ),
    ]);
  }
}

/// The three named match levels. Raw percentages are never shown.
class _MatchStylePicker extends StatelessWidget {
  final MatchStyle selected;
  final ValueChanged<MatchStyle> onChanged;

  const _MatchStylePicker({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final style in MatchStyle.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: style == selected ? null : () => onChanged(style),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: style == selected ? AppTheme.primaryColor : Theme.of(context).colorScheme.outlineVariant,
                    width: 2,
                  ),
                  color: style == selected ? AppTheme.primaryColor.withValues(alpha: 0.06) : null,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      style == selected ? Icons.radio_button_checked : Icons.radio_button_off,
                      color: style == selected ? AppTheme.primaryColor : Theme.of(context).colorScheme.onSurfaceVariant,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(style.localizedLabel(context.l10n), style: const TextStyle(fontWeight: FontWeight.w600)),
                              if (style.recommended) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryDeep,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    context.l10n.aaRecommended.toUpperCase(),
                                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(style.localizedDescription(context.l10n), style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 13)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// First-time activation: roles and match style, saved together with the switch turning on.
class _ActivationSheet extends StatefulWidget {
  final AutoApplyConfig initial;

  const _ActivationSheet({required this.initial});

  @override
  State<_ActivationSheet> createState() => _ActivationSheetState();
}

/// First switch-on, in three steps like the website: what it does (it sends real applications),
/// the roles to look for, then how close a match and how many a day.
class _ActivationSheetState extends State<_ActivationSheet> {
  late List<String> _titles = List.of(widget.initial.preferredJobTitles);
  late MatchStyle _style = widget.initial.matchStyle;
  late int _perDay = widget.initial.maxApplicationsPerDay.clamp(1, 20);
  int _step = 0;

  void _go(int step) => setState(() => _step = step);

  Widget _how(IconData icon, String text) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: scheme.primary.withValues(alpha: 0.12), shape: BoxShape.circle),
          child: Icon(icon, size: 20, color: scheme.primary),
        ),
        const SizedBox(width: 12),
        Expanded(child: Padding(padding: const EdgeInsets.only(top: 6), child: Text(text))),
      ]),
    );
  }

  List<Widget> _intro(AppLocalizations l10n) => [
        Text(l10n.aaSetupIntroTitle, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        _how(Icons.travel_explore_rounded, l10n.aaHowMatch),
        _how(Icons.send_rounded, l10n.aaHowSend),
        _how(Icons.toggle_on_outlined, l10n.aaHowControl),
      ];

  List<Widget> _roles(AppLocalizations l10n) => [
        Text(l10n.whatRoles, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 6),
        Text(l10n.aaRolesIntro, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
        const SizedBox(height: 16),
        _ChipEditor(
          title: l10n.jobTitles,
          hint: '',
          rolePicker: true,
          values: _titles,
          onChanged: (v) => setState(() => _titles = v),
        ),
        if (_titles.isEmpty) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.amber.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.info_outline_rounded, color: Colors.amber, size: 20),
              const SizedBox(width: 8),
              Expanded(child: Text(l10n.aaNoRolesWarning)),
            ]),
          ),
        ],
      ];

  List<Widget> _match(AppLocalizations l10n) => [
        Text(l10n.matchBefore, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        _MatchStylePicker(selected: _style, onChanged: (s) => setState(() => _style = s)),
        const SizedBox(height: 12),
        _SliderTile(
          label: l10n.maxPerDay,
          value: _perDay,
          min: 1,
          max: 20,
          suffix: '',
          onCommit: (v) => setState(() => _perDay = v),
        ),
        Text(l10n.aaPerDayHelp, style: TextStyle(fontSize: 14, color: Theme.of(context).colorScheme.onSurfaceVariant)),
      ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final last = _step == 2;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 16 + MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Progress: three dots, the done ones long and green.
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var i = 0; i < 3; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                height: 6,
                width: i <= _step ? 24 : 10,
                decoration: BoxDecoration(
                  color: i <= _step ? scheme.primary : scheme.outlineVariant,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
          ]),
          const SizedBox(height: 16),
          Flexible(
            child: SingleChildScrollView(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: Column(
                  key: ValueKey(_step),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: switch (_step) { 0 => _intro(l10n), 1 => _roles(l10n), _ => _match(l10n) },
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(children: [
            TextButton(
              onPressed: () => _step == 0 ? Navigator.pop(context) : _go(_step - 1),
              child: Text(_step == 0 ? l10n.notNow : l10n.cvaBack),
            ),
            const SizedBox(width: 12),
            // Expanded: the theme makes buttons full width, which a Row can't give (it drew nothing).
            Expanded(
              child: ElevatedButton(
                onPressed: () => last
                    ? Navigator.pop(
                        context,
                        AutoApplyPatch(
                          enabled: true,
                          preferredJobTitles: _titles,
                          matchStyle: _style,
                          maxApplicationsPerDay: _perDay,
                        ),
                      )
                    : _go(_step + 1),
                child: Text(last ? l10n.aaTurnOn : (_step == 1 && _titles.isEmpty ? l10n.aaSkipRoles : l10n.next)),
              ),
            ),
          ]),
        ],
      ),
    );
  }
}

class _SliderTile extends StatefulWidget {
  final String label;
  final int value;
  final int min;
  final int max;
  final String suffix;
  final ValueChanged<int> onCommit;

  const _SliderTile({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.suffix,
    required this.onCommit,
  });

  @override
  State<_SliderTile> createState() => _SliderTileState();
}

class _SliderTileState extends State<_SliderTile> {
  late double _value = widget.value.toDouble();

  @override
  void didUpdateWidget(_SliderTile old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) _value = widget.value.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(widget.label),
            Text('${_value.round()}${widget.suffix}', style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
        Slider(
          value: _value.clamp(widget.min.toDouble(), widget.max.toDouble()),
          min: widget.min.toDouble(),
          max: widget.max.toDouble(),
          divisions: widget.max - widget.min,
          onChanged: (v) => setState(() => _value = v),
          onChangeEnd: (v) => widget.onCommit(v.round()),
        ),
      ],
    );
  }
}

/// A multi-line text preference with an explicit Save button (shown only once edited).
class _TextSetting extends StatefulWidget {
  final String label;
  final String hint;
  final String value;
  final int maxLength;
  final ValueChanged<String> onSave;

  const _TextSetting({
    required this.label,
    required this.hint,
    required this.value,
    required this.maxLength,
    required this.onSave,
  });

  @override
  State<_TextSetting> createState() => _TextSettingState();
}

class _TextSettingState extends State<_TextSetting> {
  late final TextEditingController _controller = TextEditingController(text: widget.value);

  @override
  void didUpdateWidget(_TextSetting old) {
    super.didUpdateWidget(old);
    // Pick up a saved value from the server, but never overwrite what's being typed.
    if (old.value != widget.value && _controller.text == old.value) _controller.text = widget.value;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dirty = _controller.text.trim() != widget.value.trim();

    // An edit that was never saved is lost on leaving the screen, so ask first.
    return PopScope(
      canPop: !dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await confirmDiscardChanges(context) && context.mounted) Navigator.of(context).pop();
      },
      child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.label),
          const SizedBox(height: 6),
          TextField(
            controller: _controller,
            minLines: 2,
            maxLines: 5,
            maxLength: widget.maxLength,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(hintText: widget.hint, border: const OutlineInputBorder()),
            onChanged: (_) => setState(() {}),
          ),
          if (dirty)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  FocusScope.of(context).unfocus();
                  widget.onSave(_controller.text.trim());
                },
                child: Text(context.l10n.save),
              ),
            ),
        ],
      ),
    ),
    );
  }
}

class _ChipEditor extends StatelessWidget {
  final String title;
  final String hint;
  final String? help;
  final List<String> values;
  final ValueChanged<List<String>> onChanged;

  /// Roles: real job titles as you type and AI suggestions from the CV, instead of a bare text box.
  final bool rolePicker;

  const _ChipEditor({
    required this.title,
    required this.hint,
    this.help,
    required this.values,
    required this.onChanged,
    this.rolePicker = false,
  });

  Future<void> _add(BuildContext context) async {
    if (rolePicker) {
      final added = await showRolePicker(context, existing: values);
      if (added != null && added.isNotEmpty) onChanged([...values, ...added]);
      return;
    }
    final controller = TextEditingController();
    final added = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(hintText: hint),
          onSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(context.l10n.cancel)),
          TextButton(onPressed: () => Navigator.pop(ctx, controller.text), child: Text(context.l10n.add)),
        ],
      ),
    );
    controller.dispose();
    final value = added?.trim();
    if (value == null || value.isEmpty) return;
    if (values.any((e) => e.toLowerCase() == value.toLowerCase())) return;
    onChanged([...values, value]);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final value in values)
              InputChip(
                label: Text(value),
                onDeleted: () => onChanged(values.where((e) => e != value).toList()),
              ),
            ActionChip(
              avatar: const Icon(Icons.add, size: 18),
              label: Text(context.l10n.add),
              onPressed: () => _add(context),
            ),
          ],
        ),
        if (help != null) ...[
          const SizedBox(height: 4),
          Text(help!, style: TextStyle(fontSize: 14, color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ],
      ],
    );
  }
}

class _AppliedJobTile extends StatelessWidget {
  final AutoAppliedJob job;

  const _AppliedJobTile({required this.job});

  static String _statusLabel(AppLocalizations l10n, String status) => switch (status) {
        'sent' => l10n.aaSent,
        'under_review' => l10n.aaUnderReview,
        'shortlisted' => l10n.statusShortlisted,
        'interview_scheduled' => l10n.aaInterview,
        'interviewed' => l10n.statusInterviewed,
        'selected' => l10n.statusSelected,
        'rejected' => l10n.statusRejected,
        _ => status,
      };

  static const _colors = {
    'sent': Colors.blue,
    'under_review': Colors.orange,
    'shortlisted': Colors.purple,
    'interview_scheduled': Colors.green,
    'interviewed': Colors.green,
    'selected': Colors.green,
    'rejected': Colors.red,
  };

  @override
  Widget build(BuildContext context) {
    final color = _colors[job.status] ?? Theme.of(context).colorScheme.onSurfaceVariant;
    final details = [
      if (job.company != null && job.company!.isNotEmpty) job.company!,
      localizedAgo(context.l10n, job.appliedAt),
    ].where((e) => e.isNotEmpty).join(' · ');

    return Card(
      child: ListTile(
        title: Text(job.title, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Text(details),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            _statusLabel(context.l10n, job.status),
            style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
        onTap: job.slug.isEmpty
            ? null
            : () => context.pushNamed(AppRouter.jobView, pathParameters: {'slug': job.slug}),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: onRetry, child: Text(context.l10n.tryAgain)),
          ],
        ),
      ),
    );
  }
}


/// The matched jobs waiting for a run: the first ones go out in the next round (as many as the
/// daily limit still allows), the rest wait for the limit.
class _UpNext extends StatelessWidget {
  final AutoApplyStatus status;

  const _UpNext({required this.status});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final time = status.nextRunAt == null ? '' : DateFormat.Hm(l10n.localeName).format(status.nextRunAt!);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Expanded(child: Text(l10n.aaUpNext, style: Theme.of(context).textTheme.titleMedium)),
          if (status.queueTotal > 0)
            Text(l10n.aaMatchedCount(status.queueTotal), style: TextStyle(color: scheme.onSurfaceVariant)),
        ]),
        const SizedBox(height: 8),
        if (status.queue.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                Icon(Icons.hourglass_empty_rounded, color: scheme.onSurfaceVariant),
                const SizedBox(width: 12),
                Expanded(child: Text(l10n.aaUpNextEmpty, style: TextStyle(color: scheme.onSurfaceVariant))),
              ]),
            ),
          )
        else
          ...status.queue.asMap().entries.map((e) {
            final job = e.value;
            final nextRound = e.key < status.remainingToday;
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                onTap: job.slug.isEmpty
                    ? null
                    : () => context.push(AppRouter.jobViewPath.replaceFirst(':slug', Uri.encodeComponent(job.slug))),
                leading: _MatchRing(percent: (job.matchPercentage ?? 0).toInt()),
                title: Text(job.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                subtitle: Text(
                  [
                    if ((job.company ?? '').isNotEmpty) job.company!,
                    nextRound ? l10n.aaInNextRound(time) : l10n.aaAfterLimit,
                  ].join(' · '),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Icon(nextRound ? Icons.schedule_send_rounded : Icons.more_time_rounded,
                    color: nextRound ? scheme.primary : scheme.onSurfaceVariant),
              ),
            );
          }),
      ],
    );
  }
}

/// A small ring showing the match percentage.
class _MatchRing extends StatelessWidget {
  final int percent;

  const _MatchRing({required this.percent});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: 44,
      height: 44,
      child: Stack(alignment: Alignment.center, children: [
        CircularProgressIndicator(
          value: percent / 100,
          strokeWidth: 4,
          backgroundColor: scheme.outlineVariant,
          color: scheme.primary,
        ),
        Text('$percent%', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
      ]),
    );
  }
}

/// The last 14 days as a strip (how many went out each day); pick a day to see what was sent.
class _Activity extends StatefulWidget {
  final AutoApplyStatus status;

  const _Activity({required this.status});

  @override
  State<_Activity> createState() => _ActivityState();
}

class _ActivityState extends State<_Activity> {
  late DateTime _day = DateUtils.dateOnly(DateTime.now());
  Future<List<AutoAppliedJob>>? _items;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(_Activity old) {
    super.didUpdateWidget(old);
    if (old.status != widget.status) _load(); // refreshed
  }

  void _load() => _items = sl<AutoApplyDataSource>().appliedOn(_day);

  void _pick(DateTime day) => setState(() {
        _day = day;
        _load();
      });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final today = DateUtils.dateOnly(DateTime.now());
    final counts = {for (final d in widget.status.days) DateUtils.dateOnly(d.date): d.count};
    final days = List.generate(14, (i) => today.subtract(Duration(days: 13 - i)));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.aaActivity, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        SizedBox(
          height: 76,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            reverse: true, // today on the right, swipe back for earlier days
            itemCount: days.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final day = days[days.length - 1 - i];
              final n = counts[day] ?? 0;
              final selected = day == _day;
              return InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => _pick(day),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 56,
                  decoration: BoxDecoration(
                    color: selected ? scheme.primary : scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(
                      day == today ? l10n.today : DateFormat.E(l10n.localeName).format(day),
                      style: TextStyle(fontSize: 12, color: selected ? Colors.white : scheme.onSurfaceVariant),
                    ),
                    Text('${day.day}',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: selected ? Colors.white : null)),
                    Text(n == 0 ? '–' : '$n',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: selected ? Colors.white : (n > 0 ? scheme.primary : scheme.onSurfaceVariant))),
                  ]),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        FutureBuilder<List<AutoAppliedJob>>(
          future: _items,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Padding(padding: EdgeInsets.all(20), child: Center(child: AppLoader()));
            }
            final items = snap.data ?? const <AutoAppliedJob>[];
            if (items.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: Text(
                    widget.status.config.enabled ? l10n.aaNoneThatDay : l10n.aaTurnOnHint,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                ),
              );
            }
            return ContentReveal(child: Column(children: [for (final job in items) _AppliedJobTile(job: job)]));
          },
        ),
      ],
    );
  }
}
