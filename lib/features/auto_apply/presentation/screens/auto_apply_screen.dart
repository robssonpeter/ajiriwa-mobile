import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/auto_apply_status.dart';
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
                _StatsRow(stats: loaded.status.stats),
                const SizedBox(height: 12),
                _SettingsCard(config: loaded.status.config, saving: loaded.saving),
                const SizedBox(height: 20),
                Text('Recently applied', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                if (loaded.status.recent.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      loaded.status.config.enabled
                          ? "Nothing yet. We'll list every job we apply to for you here."
                          : 'Turn on Auto-Apply and the jobs we apply to will appear here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey.shade600),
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
                const Expanded(
                  child: Text('Auto-Apply', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
                Switch(
                  value: config.enabled,
                  onChanged: locked || saving
                      ? null
                      : (value) {
                          if (value && config.preferredJobTitles.isEmpty) {
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(const SnackBar(
                                content: Text('Add at least one job title below so we know what to look for.'),
                              ));
                            return;
                          }
                          context.read<AutoApplyBloc>().add(UpdateAutoApplySettingsEvent(enabled: value));
                        },
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              locked
                  ? "Auto-Apply isn't available on your current plan."
                  : config.enabled
                      ? "On. We apply to jobs that match your settings, up to ${config.maxApplicationsPerDay} a day."
                      : 'Off. Turn it on and we apply to matching jobs for you.',
              style: TextStyle(color: Colors.grey.shade600),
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
            Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
          ],
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final AutoApplyConfig config;
  final bool saving;

  const _SettingsCard({required this.config, required this.saving});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<AutoApplyBloc>();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Settings', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            _ChipEditor(
              title: 'Job titles',
              hint: 'e.g. Accountant',
              values: config.preferredJobTitles,
              onChanged: (v) => bloc.add(UpdateAutoApplySettingsEvent(preferredJobTitles: v)),
            ),
            const SizedBox(height: 16),
            _ChipEditor(
              title: 'Locations',
              hint: 'e.g. Dar es Salaam',
              values: config.preferredLocations,
              onChanged: (v) => bloc.add(UpdateAutoApplySettingsEvent(preferredLocations: v)),
            ),
            const SizedBox(height: 16),
            _SliderTile(
              label: 'Applications per day',
              value: config.maxApplicationsPerDay,
              min: 1,
              max: 20,
              suffix: '',
              onCommit: (v) => bloc.add(UpdateAutoApplySettingsEvent(maxApplicationsPerDay: v)),
            ),
            _SliderTile(
              label: 'Minimum match',
              value: config.minMatchPercentage,
              min: 30,
              max: 100,
              suffix: '%',
              onCommit: (v) => bloc.add(UpdateAutoApplySettingsEvent(minMatchPercentage: v)),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Remote jobs only'),
              value: config.applyToRemoteOnly,
              onChanged: saving
                  ? null
                  : (v) => bloc.add(UpdateAutoApplySettingsEvent(applyToRemoteOnly: v)),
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

class _ChipEditor extends StatelessWidget {
  final String title;
  final String hint;
  final List<String> values;
  final ValueChanged<List<String>> onChanged;

  const _ChipEditor({
    required this.title,
    required this.hint,
    required this.values,
    required this.onChanged,
  });

  Future<void> _add(BuildContext context) async {
    final controller = TextEditingController();
    final added = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Add ${title.toLowerCase()}'),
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
    final color = _colors[job.status] ?? Colors.grey;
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
