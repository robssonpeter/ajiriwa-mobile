import '../../../../l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import '../entities/application.dart';
import '../../../../core/utils/deadline.dart';

/// The status words, as the server numbers them (`JobApplication::STATUS`).
String applicationStatusLabel(int? status) {
  switch (status) {
    case 0:
      return 'Draft';
    case 1:
      return 'Applied';
    case 2:
      return 'Rejected';
    case 3:
      return 'Shortlisted';
    case 4:
      return 'To be interviewed';
    case 5:
      return 'Interviewed';
    case 6:
      return 'Selected';
    default:
      return 'Pending';
  }
}

/// A tint for a status number; [fallback] is used for drafts and anything unknown.
Color applicationStatusColor(int? status, Color fallback) {
  switch (status) {
    case 1:
      return Colors.blue.shade700;
    case 2:
      return Colors.red.shade700;
    case 3:
      return Colors.amber.shade800;
    case 4:
      return Colors.purple.shade600;
    case 5:
      return Colors.deepPurple.shade600;
    case 6:
      return Colors.green.shade700;
    default:
      return fallback;
  }
}

/// An icon for a status number, matching [applicationStatusLabel]'s numbering.
IconData applicationStatusIcon(int? status) {
  switch (status) {
    case 0:
      return Icons.edit_note;
    case 1:
      return Icons.send_outlined;
    case 2:
      return Icons.cancel_outlined;
    case 3:
      return Icons.star_outline;
    case 4:
      return Icons.event_available_outlined;
    case 5:
      return Icons.groups_outlined;
    case 6:
      return Icons.verified_outlined;
    default:
      return Icons.hourglass_empty;
  }
}

/// "15 Jan" (or "15 Mei" in Swahili) for a `YYYY-MM-DD` deadline; null when it cannot be read.
String? formatClosingDay(String? deadline, {String languageCode = 'en'}) {
  final date = DateTime.tryParse(deadline ?? '');
  if (date == null) return null;
  const english = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  const swahili = ['Jan', 'Feb', 'Mac', 'Apr', 'Mei', 'Jun', 'Jul', 'Ago', 'Sep', 'Okt', 'Nov', 'Des'];
  final months = languageCode == 'sw' ? swahili : english;
  return '${date.day} ${months[date.month - 1]}';
}

/// Applications in the order the "All" list shows them: drafts that can still be finished first,
/// then everything submitted, then drafts for jobs that have closed.
class GroupedApplications {
  final List<Application> unfinished;
  final List<Application> submitted;
  final List<Application> closedDrafts;

  const GroupedApplications({
    required this.unfinished,
    required this.submitted,
    required this.closedDrafts,
  });

  factory GroupedApplications.from(List<Application> applications, {DateTime? now}) {
    final unfinished = <Application>[];
    final submitted = <Application>[];
    final closed = <Application>[];

    for (final application in applications) {
      if (!application.isDraft) {
        submitted.add(application);
      } else if (application.canStillApply(now: now)) {
        unfinished.add(application);
      } else {
        closed.add(application);
      }
    }

    return GroupedApplications(unfinished: unfinished, submitted: submitted, closedDrafts: closed);
  }
}

// Kept here so the entity stays free of date logic imports.
extension ApplicationClosing on Application {
  bool canStillApply({DateTime? now}) {
    if (jobOpen == false) return false;
    return !isDeadlinePassed(deadline, now: now);
  }
}

/// The status in the app's language, from the server's status number.
String localizedApplicationStatus(AppLocalizations l10n, int? status) {
  switch (status) {
    case 0:
      return l10n.statusDraft;
    case 1:
      return l10n.statusApplied;
    case 2:
      return l10n.statusRejected;
    case 3:
      return l10n.statusShortlisted;
    case 4:
      return l10n.statusToBeInterviewed;
    case 5:
      return l10n.statusInterviewed;
    case 6:
      return l10n.statusSelected;
    default:
      return l10n.statusPending;
  }
}

/// The status in the app's language, from the server's status word ("Drafted", "Applied", ...).
String localizedApplicationStatusName(AppLocalizations l10n, String name) {
  switch (name) {
    case 'Drafted':
    case 'Draft':
      return l10n.statusDraft;
    case 'Applied':
      return l10n.statusApplied;
    case 'Rejected':
      return l10n.statusRejected;
    case 'Shortlisted':
      return l10n.statusShortlisted;
    case 'To be interviewed':
      return l10n.statusToBeInterviewed;
    case 'Interviewed':
      return l10n.statusInterviewed;
    case 'Selected':
      return l10n.statusSelected;
    default:
      return name;
  }
}
