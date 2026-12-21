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
