import '../../../../core/l10n/locale_controller.dart';
import '../../../dashboard/presentation/widgets/first_run_checklist.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/unsaved_changes_guard.dart';
import '../../domain/entities/job_alert.dart';
import '../bloc/job_alerts_bloc.dart';
import '../bloc/job_alerts_event.dart';
import '../bloc/job_alerts_state.dart';
import '../../../../core/widgets/app_loader.dart';

/// What a new alert starts with when it is created from a search ("alert me to jobs like these").
class JobAlertPrefill {
  final String? keywords;
  final String? location;

  const JobAlertPrefill({this.keywords, this.location});

  bool get isEmpty => (keywords?.trim().isEmpty ?? true) && (location?.trim().isEmpty ?? true);
}

class JobAlertsScreen extends StatelessWidget {
  /// When set, the new-alert form opens straight away with these values filled in.
  final JobAlertPrefill? prefill;

  const JobAlertsScreen({Key? key, this.prefill}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<JobAlertsBloc>()..add(LoadJobAlertsEvent()),
      child: _OpenFormOnce(
        prefill: prefill,
        child: const _JobAlertsView(),
      ),
    );
  }
}

/// Opens the new-alert form once, after the screen is up, when it was reached from a search.
class _OpenFormOnce extends StatefulWidget {
  final JobAlertPrefill? prefill;
  final Widget child;

  const _OpenFormOnce({required this.prefill, required this.child});

  @override
  State<_OpenFormOnce> createState() => _OpenFormOnceState();
}

class _OpenFormOnceState extends State<_OpenFormOnce> {
  @override
  void initState() {
    super.initState();
    final prefill = widget.prefill;
    if (prefill != null && !prefill.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _openAlertForm(context, null, prefill: prefill);
      });
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

void _openAlertForm(BuildContext context, JobAlert? existing, {JobAlertPrefill? prefill}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    enableDrag: false,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => BlocProvider.value(
      value: context.read<JobAlertsBloc>(),
      child: _AlertForm(existing: existing, prefill: prefill),
    ),
  );
}

class _JobAlertsView extends StatelessWidget {
  const _JobAlertsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.jobAlerts),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: context.l10n.newAlertTooltip,
            onPressed: () => _showAlertForm(context, null),
          ),
        ],
      ),
      body: BlocConsumer<JobAlertsBloc, JobAlertsState>(
        listener: (context, state) {
          if (state is JobAlertSaved) {
            FirstRunProgress.markAlertCreated();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: Colors.green),
            );
          } else if (state is JobAlertsError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: Colors.red),
            );
          }
        },
        builder: (context, state) => ContentReveal(
          ready: state is! JobAlertsLoading,
          child: Builder(builder: (context) {
          if (state is JobAlertsLoading) {
            return const Center(child: AppLoader());
          }

          final alerts = _alertsFrom(state);

          if (alerts.isEmpty && state is! JobAlertsLoading) {
            return _buildEmpty(context);
          }

          return Stack(
            children: [
              ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: alerts.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) =>
                    _AlertCard(alert: alerts[index]),
              ),
              if (state is JobAlertsSaving)
                const Positioned.fill(
                  child: ColoredBox(
                    color: Colors.black26,
                    child: Center(child: AppLoader()),
                  ),
                ),
            ],
          );
        })),
      ),
      floatingActionButton: BlocBuilder<JobAlertsBloc, JobAlertsState>(
        builder: (context, state) {
          final alerts = _alertsFrom(state);
          if (alerts.isEmpty) return const SizedBox.shrink();
          return FloatingActionButton.extended(
            onPressed: () => _showAlertForm(context, null),
            icon: const Icon(Icons.add),
            label: Text(context.l10n.newAlert),
            backgroundColor: AppTheme.primaryDeep,
          );
        },
      ),
    );
  }

  List<JobAlert> _alertsFrom(JobAlertsState state) {
    if (state is JobAlertsLoaded) return state.alerts;
    if (state is JobAlertsSaving) return state.alerts;
    if (state is JobAlertSaved) return state.alerts;
    return [];
  }

  Widget _buildEmpty(BuildContext context) {
    return EmptyState(
      icon: Icons.notifications_active_outlined,
      title: context.l10n.noAlertsTitle,
      message: context.l10n.noAlertsMessage,
      actionLabel: context.l10n.createAlert,
      onAction: () => _showAlertForm(context, null),
    );
  }

  void _showAlertForm(BuildContext context, JobAlert? existing) => _openAlertForm(context, existing);
}

class _AlertCard extends StatelessWidget {
  final JobAlert alert;
  const _AlertCard({required this.alert});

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
                Expanded(
                  child: Text(
                    alert.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Switch(
                  value: alert.isActive,
                  onChanged: (value) {
                    context.read<JobAlertsBloc>().add(UpdateJobAlertEvent(
                          id: alert.id,
                          name: alert.name,
                          keywords: alert.keywords,
                          location: alert.location,
                          jobTypeId: alert.jobTypeId,
                          isRemote: alert.isRemote,
                          isActive: value,
                        ));
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                if (alert.keywords != null && alert.keywords!.isNotEmpty)
                  _Chip(Icons.search, alert.keywords!),
                if (alert.location != null && alert.location!.isNotEmpty)
                  _Chip(Icons.location_on, alert.location!),
                if (alert.jobTypeName != null)
                  _Chip(Icons.work, alert.jobTypeName!),
                if (alert.isRemote)
                  _Chip(Icons.wifi, context.l10n.remote),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () => _showEdit(context),
                  icon: const Icon(Icons.edit, size: 16),
                  label: Text(context.l10n.edit),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: () => _confirmDelete(context),
                  icon: const Icon(Icons.delete, size: 16, color: Colors.red),
                  label: Text(context.l10n.delete, style: TextStyle(color: Colors.red)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showEdit(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      enableDrag: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => BlocProvider.value(
        value: context.read<JobAlertsBloc>(),
        child: _AlertForm(existing: alert),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.deleteAlert),
        content: Text(context.l10n.deleteAlertConfirm(alert.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(context.l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<JobAlertsBloc>().add(DeleteJobAlertEvent(alert.id));
            },
            child: Text(context.l10n.delete, style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _Chip(this.icon, this.label);

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 14, color: AppTheme.primaryColor),
      label: Text(label, style: const TextStyle(fontSize: 12)),
      padding: EdgeInsets.zero,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
    );
  }
}

class _AlertForm extends StatefulWidget {
  final JobAlert? existing;
  final JobAlertPrefill? prefill;
  const _AlertForm({this.existing, this.prefill});

  @override
  State<_AlertForm> createState() => _AlertFormState();
}

class _AlertFormState extends State<_AlertForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _keywordsCtrl;
  late final TextEditingController _locationCtrl;
  bool _isRemote = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.existing?.name ?? widget.prefill?.keywords ?? '');
    _keywordsCtrl = TextEditingController(text: widget.existing?.keywords ?? widget.prefill?.keywords ?? '');
    _locationCtrl = TextEditingController(text: widget.existing?.location ?? widget.prefill?.location ?? '');
    _isRemote = widget.existing?.isRemote ?? false;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _keywordsCtrl.dispose();
    _locationCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existing != null;
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: GuardedForm(
        formKey: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isEditing ? context.l10n.editJobAlert : context.l10n.createJobAlert,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameCtrl,
              decoration: InputDecoration(
                // Optional: left empty, the alert is named after its keywords or place.
                labelText: context.l10n.alertNameOptional,
                hintText: context.l10n.alertNameHint,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _keywordsCtrl,
              decoration: InputDecoration(
                labelText: context.l10n.keywords,
                hintText: 'e.g. Flutter, Laravel, Python',
                border: OutlineInputBorder(),
                helperText: context.l10n.keywordsHint,
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _locationCtrl,
              decoration: InputDecoration(
                labelText: context.l10n.locationLabel,
                hintText: context.l10n.locationExample,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.l10n.remoteOnly),
              value: _isRemote,
              onChanged: (v) => setState(() => _isRemote = v),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryDeep,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: Text(isEditing ? context.l10n.updateAlert : context.l10n.createAlert),
            ),
          ],
        ),
      ),
    );
  }

  String _alertName() {
    for (final v in [_nameCtrl.text, _keywordsCtrl.text, _locationCtrl.text]) {
      if (v.trim().isNotEmpty) return v.trim();
    }
    return context.l10n.jobAlerts;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context);
    final bloc = context.read<JobAlertsBloc>();
    if (widget.existing != null) {
      bloc.add(UpdateJobAlertEvent(
        id: widget.existing!.id,
        name: _alertName(),
        keywords: _keywordsCtrl.text.trim().isEmpty ? null : _keywordsCtrl.text.trim(),
        location: _locationCtrl.text.trim().isEmpty ? null : _locationCtrl.text.trim(),
        isRemote: _isRemote,
        isActive: widget.existing!.isActive,
      ));
    } else {
      bloc.add(CreateJobAlertEvent(
        name: _alertName(),
        keywords: _keywordsCtrl.text.trim().isEmpty ? null : _keywordsCtrl.text.trim(),
        location: _locationCtrl.text.trim().isEmpty ? null : _locationCtrl.text.trim(),
        isRemote: _isRemote,
      ));
    }
  }
}
