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
  /// The English wording, kept for logs and tests; screens use `localizedClosing`.
  final String text;

  /// True when the job closes within three days, so the text can be drawn to stand out.
  final bool urgent;

  /// Whole days from today until the closing day (0 = today).
  final int days;

  /// The closing day.
  final DateTime date;

  const ClosingInfo(this.text, {required this.urgent, required this.days, required this.date});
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
  if (days == 0) return ClosingInfo('Closes today', urgent: true, days: days, date: date);
  if (days == 1) return ClosingInfo('Closes tomorrow', urgent: true, days: days, date: date);
  if (days <= 14) return ClosingInfo('Closes in $days days', urgent: days < 3, days: days, date: date);
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  return ClosingInfo('Closes ${date.day} ${months[date.month - 1]}', urgent: false, days: days, date: date);
}
