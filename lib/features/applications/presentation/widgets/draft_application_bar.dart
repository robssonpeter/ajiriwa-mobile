import '../../../../core/l10n/locale_controller.dart';
import 'package:flutter/material.dart';

import '../../../../core/utils/deadline.dart';
import '../../domain/entities/application_details.dart';

/// The bottom bar of a draft application: finish applying while the job is open, or explain
/// that it has closed. Shows nothing when the job's slug is unknown (older API) and the job
/// is still open, because there is then no way to open it.
class DraftApplicationBar extends StatelessWidget {
  final ApplicationJob job;

  /// Called with the job's slug when the user taps Continue.
  final ValueChanged<String> onContinue;

  const DraftApplicationBar({super.key, required this.job, required this.onContinue});

  static const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  static const _monthsSw = ['Jan', 'Feb', 'Mac', 'Apr', 'Mei', 'Jun', 'Jul', 'Ago', 'Sep', 'Okt', 'Nov', 'Des'];

  String _openUntil(BuildContext context) {
    final date = DateTime.tryParse(job.deadline);
    if (date == null) return context.l10n.finishBeforeCloses;
    final months = Localizations.localeOf(context).languageCode == 'sw' ? _monthsSw : _months;
    return context.l10n.openUntil('${date.day} ${months[date.month - 1]} ${date.year}');
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final slug = job.slug;

    final Widget content;
    if (job.expired || isDeadlinePassed(job.deadline)) {
      content = Row(
        children: [
          Icon(Icons.lock_clock_outlined, color: scheme.onSurfaceVariant),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              context.l10n.jobClosedDraft,
              style: TextStyle(color: scheme.onSurfaceVariant, height: 1.35),
            ),
          ),
        ],
      );
    } else if (slug == null || slug.isEmpty) {
      return const SizedBox.shrink();
    } else {
      content = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ElevatedButton.icon(
            icon: const Icon(Icons.edit_note),
            label: Text(context.l10n.continueApplicationLong),
            onPressed: () => onContinue(slug),
          ),
          const SizedBox(height: 6),
          Text(_openUntil(context), style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
        ],
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 12), child: content),
      ),
    );
  }
}
