import '../entities/application.dart';

/// The tabs of My Applications.
class ApplicationFilter {
  ApplicationFilter._();

  static const all = 'all';
  static const submitted = 'active';
  static const drafts = 'archived';

  /// The applications a tab shows, out of those loaded so far.
  static List<Application> apply(List<Application> loaded, String filter) {
    return loaded.where((app) {
      if (filter == all) return true;
      if (filter == submitted) return !app.isDraft;
      if (filter == drafts) return app.isDraft;
      return false;
    }).toList();
  }

  /// Applications come from the server a page at a time, newest first, and a tab only filters what
  /// has arrived. A person with many recent drafts would see an empty Submitted tab while their
  /// submitted applications sat on later pages, so a filtered tab keeps asking for the next page
  /// until it has about a screenful, or there are no more.
  static bool needsMorePages({
    required String filter,
    required int visibleInTab,
    required bool hasMore,
    required bool loadingMore,
    int screenful = 8,
  }) {
    if (!hasMore || loadingMore) return false;
    // The All tab groups everything (unfinished, submitted, closed drafts): with only some pages
    // loaded, submitted applications from later pages were slotted in mid-list, out of sight, and
    // the tab looked as if it had one. It loads them all (a few small pages).
    if (filter == all) return true;
    return visibleInTab < screenful;
  }
}
