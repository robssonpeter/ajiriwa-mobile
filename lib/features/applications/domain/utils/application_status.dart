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

/// "15 Jan" for a `YYYY-MM-DD` deadline; null when it cannot be read.
String? formatClosingDay(String? deadline) {
  final date = DateTime.tryParse(deadline ?? '');
  if (date == null) return null;
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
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
