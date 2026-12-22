import '../../../../core/l10n/locale_controller.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Remembers that a job alert has been created, so the first-run checklist can tick it off.
class FirstRunProgress {
  FirstRunProgress._();

  static const _alertKey = 'first_run_alert_created';

  static Future<bool> hasCreatedAlert() async {
    try {
      return (await SharedPreferences.getInstance()).getBool(_alertKey) ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> markAlertCreated() async {
    try {
      await (await SharedPreferences.getInstance()).setBool(_alertKey, true);
    } catch (_) {}
  }
}

/// Three steps for someone who has not applied yet: complete the profile, set up an alert,
/// apply to a first job. Each opens the place where it is done.
class FirstRunChecklist extends StatelessWidget {
  final bool profileDone;
  final bool alertDone;
  final VoidCallback onProfile;
  final VoidCallback onAlert;
  final VoidCallback onApply;

  const FirstRunChecklist({
    super.key,
    required this.profileDone,
    required this.alertDone,
    required this.onProfile,
    required this.onAlert,
    required this.onApply,
  });

  @override
  Widget build(BuildContext context) {
    final steps = [
      _Step(context.l10n.stepProfile, profileDone, onProfile),
      _Step(context.l10n.stepAlert, alertDone, onAlert),
      _Step(context.l10n.stepApply, false, onApply),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.l10n.getStarted, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(
              context.l10n.stepsDone(steps.where((s) => s.done).length, steps.length),
              style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 8),
            for (var i = 0; i < steps.length; i++) _StepTile(number: i + 1, step: steps[i]),
          ],
        ),
      ),
    );
  }
}

class _Step {
  final String label;
  final bool done;
  final VoidCallback onTap;
  const _Step(this.label, this.done, this.onTap);
}

class _StepTile extends StatelessWidget {
  final int number;
  final _Step step;

  const _StepTile({required this.number, required this.step});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: step.onTap,
      borderRadius: BorderRadius.circular(10),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Row(
          children: [
            step.done
                ? Icon(Icons.check_circle, color: scheme.secondary)
                : CircleAvatar(
                    radius: 12,
                    backgroundColor: scheme.surfaceContainerHighest,
                    child: Text('$number', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                  ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                step.label,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  decoration: step.done ? TextDecoration.lineThrough : null,
                  color: step.done ? scheme.onSurfaceVariant : null,
                ),
              ),
            ),
            Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}
