import 'dart:async';
import '../../features/assistant/presentation/ari_animation.dart';
import 'package:flutter/rendering.dart';
import '../../features/assistant/presentation/assistant_screen.dart';
import 'sign_in_required.dart';
import '../../features/auth/presentation/bloc/auth_state.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../l10n/locale_controller.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../navigation/app_router.dart';
import '../theme/app_theme.dart';
import '../update/app_update.dart';

/// Main screen with bottom navigation
class MainScreen extends StatefulWidget {
  /// The location from the GoRouter
  final String location;

  /// The child widget to display in the body
  final Widget child;

  /// Constructor
  const MainScreen({
    Key? key,
    required this.location,
    required this.child,
  }) : super(key: key);

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  /// The assistant button steps aside while a list is scrolled down, so it never sits on the
  /// last item; it comes back when the user scrolls up.
  final _assistantVisible = ValueNotifier(true);

  String get location => widget.location;

  @override
  void initState() {
    super.initState();
    // Once per launch, after the first frame: a new version (can wait) or a minimum (must update).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(promptForUpdateIfNeeded(context));
    });
  }

  @override
  void dispose() {
    _assistantVisible.dispose();
    super.dispose();
  }

  bool _onScroll(UserScrollNotification n) {
    if (n.metrics.axis != Axis.vertical) return false;
    if (n.direction == ScrollDirection.reverse) {
      _assistantVisible.value = false;
    } else if (n.direction == ScrollDirection.forward) {
      _assistantVisible.value = true;
    }
    return false;
  }

  @override
  void didUpdateWidget(MainScreen old) {
    super.didUpdateWidget(old);
    // A different tab: show it again.
    if (old.location != widget.location) _assistantVisible.value = true;
  }

  @override
  /// System Back while the tab shell is the top page. Left to the router, Back closed the app after a
  /// full-screen page (an assessment, the CV preview) had been opened from a tab and closed again,
  /// and on any tab other than the dashboard. Now: close what is open inside the shell (a page,
  /// sheet or dialog, respecting their own Back handling), else go to the dashboard, and only leave
  /// the app from the dashboard.
  Future<bool> _onBack() async {
    // A page above the shell (outside the tabs) handles its own Back.
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return false;
    final shell = AppRouter.shellNavigatorKey.currentState;
    if (shell != null && shell.canPop()) {
      await shell.maybePop();
      return true;
    }
    if (!location.startsWith(AppRouter.dashboardPath)) {
      context.go(AppRouter.dashboardPath);
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    // Guests can browse jobs; instead of tabs they get a way to sign in or register.
    final signedIn = context.watch<AuthBloc>().state is Authenticated;

    return BackButtonListener(
      onBackButtonPressed: _onBack,
      child: Scaffold(
      body: NotificationListener<UserScrollNotification>(onNotification: _onScroll, child: widget.child),
      // The Ajiriwa assistant, from every tab; it is told which screen it was opened from.
      floatingActionButton: signedIn
          ? ListenableBuilder(
              // Hidden while scrolling down, while a sheet or dialog is open in the tabs, and while the
              // keyboard is up: it was drawn on top of all three.
              listenable: Listenable.merge([_assistantVisible, AppRouter.shellPopups.open]),
              // Ari waving on a white button with a green ring (a green button around a white
              // picture looked pasted on)
              child: AriButton(
                tooltip: context.l10n.assistantOpenTooltip,
                onPressed: () => AssistantScreen.open(context, location: location),
              ),
              builder: (context, fab) {
                final visible = _assistantVisible.value &&
                    AppRouter.shellPopups.open.value == 0 &&
                    MediaQuery.viewInsetsOf(context).bottom == 0;
                return AnimatedSlide(
                offset: visible ? Offset.zero : const Offset(0, 2),
                duration: const Duration(milliseconds: 200),
                child: AnimatedOpacity(
                  opacity: visible ? 1 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: IgnorePointer(ignoring: !visible, child: fab),
                ),
              );
              },
            )
          : null,
      bottomNavigationBar: !signedIn
          ? const GuestBar()
          : DecoratedBox(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant)),
              ),
              child: NavigationBar(
                selectedIndex: AppRouter.getTabIndex(location),
                onDestinationSelected: (index) => _onItemTapped(context, index),
                labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                destinations: [
                  NavigationDestination(
                    icon: const Icon(Icons.dashboard_outlined),
                    selectedIcon: const Icon(Icons.dashboard),
                    label: context.l10n.navDashboard,
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.work_outline),
                    selectedIcon: const Icon(Icons.work),
                    label: context.l10n.navJobs,
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.description_outlined),
                    selectedIcon: const Icon(Icons.description),
                    label: context.l10n.navApplications,
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.bookmark_border),
                    selectedIcon: const Icon(Icons.bookmark),
                    label: context.l10n.navSaved,
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.person_outline),
                    selectedIcon: const Icon(Icons.person),
                    label: context.l10n.navProfile,
                  ),
                ],
              ),
            ),
    ),
    );
  }

  /// Handle bottom navigation item tap
  void _onItemTapped(BuildContext context, int index) {
    switch (index) {
      case AppRouter.dashboardTabIndex:
        context.goNamed(AppRouter.dashboard);
        break;
      case AppRouter.jobsTabIndex:
        context.goNamed(AppRouter.jobs);
        break;
      case AppRouter.applicationsTabIndex:
        context.goNamed(AppRouter.applications);
        break;
      case AppRouter.savedJobsTabIndex:
        context.goNamed(AppRouter.savedJobs);
        break;
      case AppRouter.profileTabIndex:
        context.goNamed(AppRouter.profile);
        break;
    }
  }
}
