import '../../../core/navigation/app_router.dart';
import '../../../core/push/push_service.dart';
import '../domain/entities/app_notification.dart';

/// Where tapping a notification should take the user, or null when there is no screen for it.
class NotificationDestination {
  const NotificationDestination._();

  /// Whether [path] is one of the bottom-navigation tabs.
  static bool isTab(String path) => const {
        AppRouter.dashboardPath,
        AppRouter.jobsPath,
        AppRouter.applicationsPath,
        AppRouter.savedJobsPath,
        AppRouter.profilePath,
      }.contains(path);

  /// Notifications about an interview that is coming up: the place to confirm attendance (My
  /// Interviews) is where tapping them leads, not the application they belong to.
  static const _interviewKinds = {'interview_scheduled', 'interview_reminder', 'interview_self_schedule'};

  static String? resolve(AppNotification n) {
    if (_interviewKinds.contains(n.kind)) return AppRouter.interviewsPath;

    // An assessment invitation opens the test itself, not the application it belongs to.
    if (n.kind == 'assessment_invitation') {
      final path = PushService.pathFor({'url': n.actionUrl});
      if (path != null) return path;
    }

    // A reminder to finish a draft links to the apply page (/apply/<slug>): open the job and
    // start applying right away.
    final apply = RegExp(r'/apply/([^/?#]+)').firstMatch(n.actionUrl ?? '');
    if (apply != null) return '/job/${apply.group(1)}?apply=1';

    // The most specific target wins: the application itself, then the job, then the link.
    final applicationId = n.applicationId;
    if (applicationId != null) return '/application/$applicationId';

    final slug = n.jobSlug;
    if (slug != null && slug.isNotEmpty) return '/job/$slug';

    final url = n.actionUrl;
    if (url == null || url.isEmpty) return null;

    final path = PushService.pathFor({'url': url});
    if (path != null) return path;

    // Pages that only exist on the website, where a sensible app screen exists.
    final lower = url.toLowerCase();
    if (lower.contains('browse')) return AppRouter.jobsPath;
    return null;
  }
}
