import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/bloc/auth_state.dart';
import '../navigation/app_router.dart';
import 'activity_tracker.dart';

/// Records a screen view each time the router settles somewhere new. fullPath is the route template
/// (`/job/:slug`), so ids never reach the analytics and the same screen groups together.
///
/// A screen counts once it has stayed for a moment and the sign-in check has finished: start-up
/// sits on /login while that check runs, and counting it made /login as "visited" as the dashboard.
/// Someone who is really signed out still has /login counted, once the check says so.
void startScreenTracking({Duration settle = const Duration(milliseconds: 600)}) {
  final delegate = AppRouter.router.routerDelegate;
  Timer? pending;

  bool signInChecked() {
    final context = delegate.navigatorKey.currentContext;
    if (context == null) return false;
    try {
      final state = context.read<AuthBloc>().state;
      return state is! AuthInitial && state is! AuthLoading;
    } catch (_) {
      return true; // no AuthBloc above the router: nothing to wait for
    }
  }

  void check(String path, int tries) {
    if (delegate.currentConfiguration.fullPath != path) return; // moved on: that one counts instead
    if (signInChecked() || tries >= 20) {
      ActivityTracker.instance.screen(path);
    } else {
      pending = Timer(const Duration(milliseconds: 300), () => check(path, tries + 1));
    }
  }

  void onRoute() {
    final path = delegate.currentConfiguration.fullPath;
    if (path.isEmpty) return;
    pending?.cancel();
    pending = Timer(settle, () => check(path, 0));
  }

  delegate.addListener(onRoute);
  onRoute();
}
