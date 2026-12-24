import '../../../core/navigation/app_router.dart';
import '../../../l10n/app_localizations.dart';
import '../data/assistant_api.dart';

/// Where a link from the assistant goes in the app.
sealed class AssistantDestination {
  const AssistantDestination();
}

/// A bottom tab: replaces the stack.
class GoToTab extends AssistantDestination {
  final String location;
  const GoToTab(this.location);
}

/// A screen opened on top of the chat, so Back returns to it.
class PushScreen extends AssistantDestination {
  final String location;
  const PushScreen(this.location);
}

/// The plans, wherever this build sells them.
class OpenPlans extends AssistantDestination {
  const OpenPlans();
}

/// The website path the assistant used (it knows the website's pages), as an app screen.
/// Null when the app has no such screen.
AssistantDestination? destinationFor(String route) {
  final uri = Uri.tryParse(route.trim());
  if (uri == null) return null;
  final path = uri.path.replaceAll(RegExp(r'/+$'), '');
  final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();

  final jobSlug = uri.queryParameters['job'];
  if (path == '/browse/jobs' && jobSlug != null && jobSlug.isNotEmpty) {
    return PushScreen(_job(jobSlug));
  }
  if (segments.length == 2 && const {'apply', 'view-job', 'job', 'jobs'}.contains(segments[0])) {
    return PushScreen(_job(segments[1]));
  }

  switch (path) {
    case '':
    case '/dashboard':
      return const GoToTab(AppRouter.dashboardPath);
    case '/browse/jobs':
    case '/jobs':
      return const GoToTab(AppRouter.jobsPath);
    case '/my-applications':
      return const GoToTab(AppRouter.applicationsPath);
    case '/my-interviews':
      return const GoToTab(AppRouter.interviewsPath);
    case '/save-jobs':
    case '/saved-jobs':
      return const GoToTab(AppRouter.savedJobsPath);
    case '/user/profile':
    case '/profile':
      return const GoToTab(AppRouter.profilePath);
    case '/notifications':
      return const GoToTab(AppRouter.notificationsPath);
    case '/my-resume':
      return const PushScreen(AppRouter.resumeViewPath);
    case '/my-resume/edit':
      return const PushScreen(AppRouter.resumeEditPath);
    case '/candidate/job-alerts':
      return const PushScreen(AppRouter.jobAlertsPath);
    case '/auto-apply':
    case '/auto-apply/settings':
      return const PushScreen(AppRouter.autoApplyPath);
    case '/subscription/select':
    case '/subscription':
    case '/pricing':
      return const OpenPlans();
  }
  return null;
}

String _job(String slug) => AppRouter.jobViewPath.replaceFirst(':slug', Uri.encodeComponent(slug));

/// What the assistant is told about the screen it was opened from, as the website page with the
/// same content (the server's skills and page-aware answers key on website paths).
AssistantScreenContext screenContextFor(String location) {
  final uri = Uri.tryParse(location) ?? Uri();
  final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();

  if (segments.length == 2 && segments[0] == 'job') {
    final slug = Uri.decodeComponent(segments[1]);
    return AssistantScreenContext(path: '/browse/jobs?job=$slug', data: {'job_slug': slug});
  }

  final path = '/${segments.join('/')}';
  if (path.startsWith('/resume/edit')) return const AssistantScreenContext(path: '/my-resume/edit', title: 'Edit CV');
  const pages = {
    '/dashboard': ('/dashboard', 'Dashboard'),
    '/jobs': ('/browse/jobs', 'Jobs'),
    '/applications': ('/my-applications', 'My applications'),
    '/interviews': ('/my-interviews', 'My interviews'),
    '/saved-jobs': ('/save-jobs', 'Saved jobs'),
    '/profile': ('/user/profile', 'Profile'),
    '/resume/view': ('/my-resume', 'My CV'),
    '/notifications': ('/notifications', 'Notifications'),
    '/subscription': ('/subscription/select', 'Plans'),
    '/job-alerts': ('/candidate/job-alerts', 'Job alerts'),
    '/auto-apply': ('/auto-apply', 'Auto-apply'),
  };
  final page = pages[path] ?? pages['/dashboard']!;
  return AssistantScreenContext(path: page.$1, title: page.$2);
}

/// "Looking for jobs…" while a tool runs, in the app's language.
String toolStatusLabel(AppLocalizations l10n, String? tool) {
  if (tool == null) return l10n.assistantThinking;
  if (const {'search_jobs', 'get_job_recommendations'}.contains(tool)) return l10n.assistantToolJobs;
  if (const {'get_job_details', 'resolve_job_slug'}.contains(tool)) return l10n.assistantToolJob;
  if (const {'get_saved_jobs', 'save_job', 'unsave_job'}.contains(tool)) return l10n.assistantToolSaved;
  if (const {'get_my_applications', 'get_application_stats', 'withdraw_application', 'get_my_stats'}.contains(tool)) {
    return l10n.assistantToolApplications;
  }
  if (tool == 'generate_cover_letter') return l10n.assistantToolCoverLetter;
  if (tool == 'apply_to_job') return l10n.assistantToolApply;
  if (const {'run_pre_application_analysis', 'start_cv_optimization', 'check_cv_optimization', 'run_cv_optimization'}
      .contains(tool)) {
    return l10n.assistantToolAnalysis;
  }
  if (const {'get_cv_full_profile', 'get_profile_data', 'get_profile_completeness', 'get_cv_templates'}
      .contains(tool)) {
    return l10n.assistantToolCvRead;
  }
  if (tool.startsWith('add_cv_') ||
      tool.startsWith('update_cv_') ||
      tool.startsWith('delete_cv_') ||
      tool == 'update_profile') {
    return l10n.assistantToolCvWrite;
  }
  if (const {'get_subscription_plan', 'list_premium_features'}.contains(tool)) return l10n.assistantToolPlan;
  // Tools added on the server later: guess from the name rather than say nothing useful.
  if (tool.contains('cover_letter')) return l10n.assistantToolCoverLetter;
  if (tool.contains('application')) return l10n.assistantToolApplications;
  if (tool.contains('job')) return l10n.assistantToolJobs;
  if (tool.contains('cv') || tool.contains('profile') || tool.contains('template') || tool.contains('resume')) {
    return l10n.assistantToolCvRead;
  }
  if (tool.contains('plan') || tool.contains('subscription')) return l10n.assistantToolPlan;
  return l10n.assistantToolGeneric;
}
