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
        builder: (context, state) {
          if (state is AutoApplyLoading || state is AutoApplyInitial) {
            return const Center(child: CircularProgressIndicator());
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
                      title: const Text('Preferences'),
                      subtitle: const Text('You can set these once Auto-Apply is on for your account.'),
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
                  Text('Recently applied', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                ],
                if (!loaded.status.canAutoApply && !loaded.status.config.enabled)
                  const SizedBox.shrink()
                else if (loaded.status.recent.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      loaded.status.config.enabled
                          ? "Nothing yet. We'll list every job we apply to for you here."
                          : 'Turn on Auto-Apply and the jobs we apply to will appear here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                    ),
                  )
                else
                  ...loaded.status.recent.map((job) => _AppliedJobTile(job: job)),
              ],
            ),
          );
        },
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
                  ? "This isn't switched on for your account."
                  : config.enabled
                      ? 'On. We apply to jobs that match your preferences, up to ${config.maxApplicationsPerDay} a day.'
                      : 'Off. Turn it on and we apply to matching jobs for you.',
              style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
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
        Expanded(child: _Stat(label: 'Today', value: stats.appliedToday)),
        const SizedBox(width: 8),
        Expanded(child: _Stat(label: 'Last 7 days', value: stats.appliedLast7Days)),
        const SizedBox(width: 8),
        Expanded(child: _Stat(label: 'Total', value: stats.appliedTotal)),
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
            const _SectionTitle('Match style'),
            const SizedBox(height: 4),
            Text(
              'How closely should a job match your profile before we apply?',
              style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 13),
            ),
            const SizedBox(height: 10),
            _MatchStylePicker(
              selected: config.matchStyle,
              onChanged: (style) => save(AutoApplyPatch(matchStyle: style)),
            ),
            const SizedBox(height: 24),
            const _SectionTitle('Job preferences'),
            const SizedBox(height: 12),
            _ChipEditor(
              title: 'Job titles',
              hint: 'e.g. Accountant',
              help: 'Leave empty to apply to all.',
              values: config.preferredJobTitles,
              onChanged: (v) => save(AutoApplyPatch(preferredJobTitles: v)),
            ),
            const SizedBox(height: 16),
            _ChipEditor(
              title: 'Locations',
              hint: 'e.g. Dar es Salaam',
              help: 'Leave empty to apply to all locations.',
              values: config.preferredLocations,
              onChanged: (v) => save(AutoApplyPatch(preferredLocations: v)),
            ),
            const SizedBox(height: 16),
            _ChipEditor(
              title: 'Industries',
              hint: 'e.g. Technology',
              help: 'Leave empty to apply to all industries.',
              values: config.preferredIndustries,
              onChanged: (v) => save(AutoApplyPatch(preferredIndustries: v)),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Remote jobs only'),
              value: config.applyToRemoteOnly,
              onChanged: saving ? null : (v) => save(AutoApplyPatch(applyToRemoteOnly: v)),
            ),
            Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                childrenPadding: EdgeInsets.zero,
                title: const Text('Filters', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Companies and keywords to include or skip'),
                children: [
                  const SizedBox(height: 8),
                  _ChipEditor(
                    title: 'Excluded companies',
                    hint: 'e.g. Acme Corp',
                    help: 'We skip jobs from these companies.',
                    values: config.excludedCompanies,
                    onChanged: (v) => save(AutoApplyPatch(excludedCompanies: v)),
                  ),
                  const SizedBox(height: 16),
                  _ChipEditor(
                    title: 'Keywords to include',
                    hint: 'e.g. senior',
                    help: 'Only apply to jobs whose description contains these words.',
                    values: config.keywords,
                    onChanged: (v) => save(AutoApplyPatch(keywords: v)),
                  ),
                  const SizedBox(height: 16),
                  _ChipEditor(
                    title: 'Keywords to exclude',
                    hint: 'e.g. internship',
                    help: 'Skip jobs whose description contains these words.',
                    values: config.excludedKeywords,
                    onChanged: (v) => save(AutoApplyPatch(excludedKeywords: v)),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const _SectionTitle('Applications'),
            const SizedBox(height: 8),
            _SliderTile(
              label: 'Maximum per day',
              value: config.maxApplicationsPerDay,
              min: 1,
              max: 20,
              suffix: '',
              onCommit: (v) => save(AutoApplyPatch(maxApplicationsPerDay: v)),
            ),
            if (status.canOptimizeCv)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Tailor my CV for each job'),
                subtitle: const Text("AI adjusts your CV's wording to each job before applying."),
                value: config.optimizeCv,
                onChanged: saving ? null : (v) => save(AutoApplyPatch(optimizeCv: v)),
              ),
            _TextSetting(
              label: 'Cover letter instructions',
              hint: 'Tone, style, or points to emphasise',
              value: config.coverLetterInstructions,
              maxLength: 1000,
              onSave: (v) => save(AutoApplyPatch(coverLetterInstructions: v)),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Send a follow-up'),
              value: config.sendFollowUp,
              onChanged: saving ? null : (v) => save(AutoApplyPatch(sendFollowUp: v)),
            ),
            if (config.sendFollowUp)
              _SliderTile(
                label: 'Follow up after',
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
                              Text(style.label, style: const TextStyle(fontWeight: FontWeight.w600)),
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
                          Text(style.description, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 13)),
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
            Text('Activate Auto-Apply', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              'Two quick questions and you are done. You can change these any time.',
              style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 20),
            _ChipEditor(
              title: 'What kind of roles are you looking for?',
              hint: 'e.g. Accountant',
              help: "We'll prioritise jobs with titles like these. Leave empty to apply to all.",
              values: _titles,
              onChanged: (v) => setState(() => _titles = v),
            ),
            const SizedBox(height: 20),
            const Text('How closely should jobs match before we apply?'),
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
                child: const Text('Activate'),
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
                child: const Text('Save'),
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
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, controller.text), child: const Text('Add')),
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
              label: const Text('Add'),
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

  static const _labels = {
    'sent': 'Sent',
    'under_review': 'Under review',
    'shortlisted': 'Shortlisted',
    'interview_scheduled': 'Interview',
    'interviewed': 'Interviewed',
    'selected': 'Selected',
    'rejected': 'Rejected',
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

  static String _ago(DateTime? time) {
    if (time == null) return '';
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${time.day}/${time.month}/${time.year}';
  }

  @override
  Widget build(BuildContext context) {
    final color = _colors[job.status] ?? Theme.of(context).colorScheme.onSurfaceVariant;
    final details = [
      if (job.company != null && job.company!.isNotEmpty) job.company!,
      _ago(job.appliedAt),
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
            _labels[job.status] ?? job.status,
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
            ElevatedButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}
