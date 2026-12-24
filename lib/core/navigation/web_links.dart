import 'app_router.dart';

/// Website addresses (www.ajiriwa.net/...) as app screens: for links opened on the phone (Android App
/// Links, iOS Universal Links) and for the link a push notification carries. Null when the app has
/// no screen for that page, so it stays on the website.
///
/// The Android manifest and the website's /.well-known files list the same paths (see
/// [appLinkPathPrefixes]); a page added here must be added there too.
class WebLinks {
  const WebLinks._();

  static const _hosts = {'www.ajiriwa.net', 'ajiriwa.net'};

  /// The path prefixes the app claims on www.ajiriwa.net.
  static const appLinkPathPrefixes = [
    '/view-job/',
    '/job-amp/',
    '/apply/',
    '/browse/jobs',
    '/assessment/',
    '/my-applications',
    '/my-interviews',
    '/interview/schedule/',
    '/save-jobs',
    '/my-resume',
    '/candidate/job-alerts',
    '/auto-apply',
    '/subscription/select',
    '/notifications',
    '/dashboard',
  ];

  /// The app location for a website [uri] (absolute or just a path), or null.
  static String? appLocationFor(Uri uri) {
    if (uri.hasAuthority && !_hosts.contains(uri.host.toLowerCase())) return null;
    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    if (segments.isEmpty) return null;
    final path = '/${segments.join('/')}';

    String job(String slug) => AppRouter.jobViewPath.replaceFirst(':slug', slug);

    // One job: the shared link (/view-job/<slug>), its AMP copy, the apply page and the browse page's
    // ?job=<slug> panel.
    if (segments.length >= 2 && const {'view-job', 'job-amp'}.contains(segments[0])) return job(segments[1]);
    if (segments.length == 3 && segments[0] == 'candidate' && segments[1] == 'job') return job(segments[2]);
    if (segments.length == 2 && segments[0] == 'apply') return '${job(segments[1])}?apply=1';
    if (path == '/browse/jobs') {
      final slug = uri.queryParameters['job'];
      return slug != null && slug.isNotEmpty ? job(slug) : AppRouter.jobsPath;
    }

    // A timed assessment: the landing page and the test itself.
    if (segments.length >= 2 && segments[0] == 'assessment') return '${AppRouter.assessmentsPath}/${segments[1]}';

    if (path == '/my-applications') return AppRouter.applicationsPath;
    // Interviews, and an employer's offer of times (/interview/schedule/<token>), are confirmed there.
    if (path == '/my-interviews' || path.startsWith('/interview/schedule/')) return AppRouter.interviewsPath;
    if (path == '/save-jobs') return AppRouter.savedJobsPath;
    if (path == '/my-resume') return AppRouter.resumeViewPath;
    if (path.startsWith('/my-resume/edit')) return AppRouter.resumeEditPath;
    if (path == '/candidate/job-alerts') return AppRouter.jobAlertsPath;
    if (path.startsWith('/auto-apply')) return AppRouter.autoApplyPath;
    if (path == '/subscription/select') return AppRouter.subscriptionPath;
    if (path == '/notifications') return AppRouter.notificationsPath;
    if (path == '/dashboard') return AppRouter.dashboardPath;
    if (path == '/user/profile') return AppRouter.profilePath;
    return null;
  }

  /// Whether [uri] is a website address the router should turn into an app screen (and not one of the
  /// app's own locations, some of which look the same).
  static String? redirectFor(Uri uri) {
    final location = appLocationFor(uri);
    if (location == null) return null;
    final current = uri.hasQuery ? '${uri.path}?${uri.query}' : uri.path;
    return location == current ? null : location;
  }
}
