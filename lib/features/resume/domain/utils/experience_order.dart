import '../entities/experience.dart';

/// Newest first, with the jobs someone still holds at the top. Entries whose start date cannot
/// be read keep their place at the end rather than being dropped or jumbled.
List<Experience> sortExperiencesNewestFirst(List<Experience> experiences) {
  DateTime? start(Experience e) => DateTime.tryParse(e.startDate);

  final indexed = experiences.asMap().entries.toList();
  indexed.sort((a, b) {
    if (a.value.isCurrent != b.value.isCurrent) return a.value.isCurrent ? -1 : 1;

    final da = start(a.value);
    final db = start(b.value);
    if (da != null && db != null) {
      final byDate = db.compareTo(da);
      if (byDate != 0) return byDate;
    } else if (da != null) {
      return -1;
    } else if (db != null) {
      return 1;
    }
    return a.key.compareTo(b.key);
  });
  return [for (final entry in indexed) entry.value];
}
