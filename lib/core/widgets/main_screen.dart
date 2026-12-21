import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../navigation/app_router.dart';
import '../theme/app_theme.dart';

/// Main screen with bottom navigation
class MainScreen extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant)),
        ),
        child: NavigationBar(
          selectedIndex: AppRouter.getTabIndex(location),
          onDestinationSelected: (index) => _onItemTapped(context, index),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(Icons.work_outline),
              selectedIcon: Icon(Icons.work),
              label: 'Jobs',
            ),
            NavigationDestination(
              icon: Icon(Icons.description_outlined),
              selectedIcon: Icon(Icons.description),
              label: 'Applications',
            ),
            NavigationDestination(
              icon: Icon(Icons.bookmark_border),
              selectedIcon: Icon(Icons.bookmark),
              label: 'Saved',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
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