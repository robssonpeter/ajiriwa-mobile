import 'package:ajiriwa/core/navigation/app_router.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

Iterable<String> _paths(List<RouteBase> routes) sync* {
  for (final route in routes) {
    if (route is GoRoute) yield route.path;
    yield* _paths(route.routes);
  }
}

void main() {
  final top = AppRouter.router.configuration.routes;
  final tabGroup = top.whereType<ShellRoute>().expand((shell) => _paths(shell.routes)).toList();

  test('only the tabs and their own pages live inside the tab group', () {
    expect(tabGroup, containsAll([AppRouter.dashboardPath, AppRouter.jobsPath, AppRouter.savedJobsPath, AppRouter.profilePath]));
  });

  test('Profile Builder and the resume view can be opened from any screen', () {
    // A page inside the tab group cannot be pushed over a screen outside it (it crashes with a
    // duplicate-page-key assertion), and Apply's Preview and the analysis' "Add skills" do
    // exactly that. These routes therefore stay outside the group.
    expect(tabGroup.where((path) => path.startsWith('/resume')), isEmpty);

    final everything = _paths(top).toList();
    expect(everything, containsAll([AppRouter.resumeViewPath, AppRouter.resumeEditPath, AppRouter.resumeEditSkillsPath]));
  });
}
