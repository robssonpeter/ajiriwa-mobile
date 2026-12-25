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

class _AutoApplyView extends StatelessWidget {
  const _AutoApplyView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Auto-Apply')),
      body: BlocConsumer<AutoApplyBloc, AutoApplyState>(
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
                _StatusCard(status: loaded.status, saving: loaded.saving),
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
                  const SizedBox(height: 12),
                  _SettingsCard(status: loaded.status, saving: loaded.saving),
                  const SizedBox(height: 20),
                  Text(context.l10n.recentlyApplied, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                ],
                if (!loaded.status.canAutoApply && !loaded.status.config.enabled)
                  const SizedBox.shrink()
                else if (loaded.status.recent.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      loaded.status.config.enabled
                          ? context.l10n.aaNothingYet
                          : context.l10n.aaTurnOnHint,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                    ),
                  )
                else
                  ...loaded.status.recent.map((job) => _AppliedJobTile(job: job)),
              ],
            ),
          );
        })),
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  final AutoApplyStatus status;
  final bool saving;

  const _StatusCard({required this.status, required this.saving});

  Future<void> _toggle(BuildContext context, bool value) async {
    final bloc = context.read<AutoApplyBloc>();

    // First activation goes through the short setup (roles + match style), like the web.
    if (value && !status.setupCompleted) {
      final patch = await showModalBottomSheet<AutoApplyPatch>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => _ActivationSheet(initial: status.config),
      );
      if (patch != null) bloc.add(UpdateAutoApplySettingsEvent(patch));
      return;
    }

    bloc.add(UpdateAutoApplySettingsEvent(AutoApplyPatch(enabled: value)));
  }

  @override
  Widget build(BuildContext context) {
    final config = status.config;
    final locked = !status.canAutoApply && !config.enabled;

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
                  value: config.enabled,
                  onChanged: locked || saving ? null : (value) => _toggle(context, value),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              locked
                  ? context.l10n.aaComesWithPlan
                  : config.enabled
                      ? context.l10n.aaOnDescription(config.maxApplicationsPerDay)
                      : context.l10n.aaOffDescription,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
            // Not a dead end: where Auto-Apply can be had (the dashboard advertises it).
            if (locked) ...[
              const SizedBox(height: 12),
              UpgradeButton(
                inAppLabel: context.l10n.viewPlans,
                onInApp: () => context.push(AppRouter.subscriptionPath),
              ),
            ],
          ],
        ),
      ),
    );
  }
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
            _SectionTitle(context.l10n.matchStyle),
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
            _SectionTitle(context.l10n.jobPreferences),
            const SizedBox(height: 12),
            _ChipEditor(
              title: context.l10n.jobTitles,
              hint: 'e.g. Accountant',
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
            _SectionTitle(context.l10n.navApplications),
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

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) =>
      Text(text, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16));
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
                                  child: const Text(
                                    'RECOMMENDED',
                                    style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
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

class _ActivationSheetState extends State<_ActivationSheet> {
  late List<String> _titles = List.of(widget.initial.preferredJobTitles);
  late MatchStyle _style = widget.initial.matchStyle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(context.l10n.activateAutoApply, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              context.l10n.activateIntro,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 20),
            _ChipEditor(
              title: context.l10n.whatRoles,
              hint: 'e.g. Accountant',
              help: context.l10n.weWillPrioritise,
              values: _titles,
              onChanged: (v) => setState(() => _titles = v),
            ),
            const SizedBox(height: 20),
            Text(context.l10n.matchBefore),
            const SizedBox(height: 10),
            _MatchStylePicker(selected: _style, onChanged: (s) => setState(() => _style = s)),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(
                  context,
                  AutoApplyPatch(enabled: true, preferredJobTitles: _titles, matchStyle: _style),
                ),
                child: Text(context.l10n.activate),
              ),
            ),
          ],
        ),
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

  const _ChipEditor({
    required this.title,
    required this.hint,
    this.help,
    required this.values,
    required this.onChanged,
  });

  Future<void> _add(BuildContext context) async {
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
