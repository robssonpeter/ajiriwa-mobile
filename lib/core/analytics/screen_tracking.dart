import '../navigation/app_router.dart';
import 'activity_tracker.dart';

/// Records a screen view each time the router lands somewhere new. fullPath is the route template
/// (`/job/:slug`), so ids never reach the analytics and the same screen groups together.
void startScreenTracking() {
  final delegate = AppRouter.router.routerDelegate;
  void onRoute() {
    final path = delegate.currentConfiguration.fullPath;
    if (path.isNotEmpty) ActivityTracker.instance.screen(path);
  }

  delegate.addListener(onRoute);
  onRoute();
}
