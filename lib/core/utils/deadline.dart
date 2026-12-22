/// Whether a job's deadline (a `YYYY-MM-DD` date, optionally with a time) has passed.
///
/// A job stays open through its deadline day, like the server's own check
/// (`deadline >= today`). An empty or unreadable deadline counts as not passed, so a bad value
/// never hides an open job.
bool isDeadlinePassed(String? deadline, {DateTime? now}) {
  final date = DateTime.tryParse(deadline ?? '');
  if (date == null) return false;
  final today = now ?? DateTime.now();
  return DateTime(date.year, date.month, date.day).isBefore(DateTime(today.year, today.month, today.day));
}

/// How a job's closing date reads on a card: "Closes today", "Closes in 3 days", "Closes 15 Jan".
class ClosingInfo {
  final String text;

  /// True when the job closes within three days, so the text can be drawn to stand out.
  final bool urgent;

  const ClosingInfo(this.text, {required this.urgent});
}

/// The closing text for a `YYYY-MM-DD` deadline, or null when it is missing, unreadable or past
/// (a closed job shows as closed elsewhere).
ClosingInfo? closingInfo(String? deadline, {DateTime? now}) {
  final date = DateTime.tryParse(deadline ?? '');
  if (date == null) return null;
  final today = now ?? DateTime.now();
  final days = DateTime(date.year, date.month, date.day)
      .difference(DateTime(today.year, today.month, today.day))
      .inDays;
  if (days < 0) return null;
  if (days == 0) return const ClosingInfo('Closes today', urgent: true);
  if (days == 1) return const ClosingInfo('Closes tomorrow', urgent: true);
  if (days <= 14) return ClosingInfo('Closes in $days days', urgent: days < 3);
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  return ClosingInfo('Closes ${date.day} ${months[date.month - 1]}', urgent: false);
}
