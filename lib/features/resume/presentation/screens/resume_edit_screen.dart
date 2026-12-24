import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/navigation/app_router.dart';
import '../../../../core/widgets/app_loader.dart';

/// Resume edit screen - main entry point for resume editing
/// This screen redirects to the personal information section by default
class ResumeEditScreen extends StatelessWidget {
  /// Constructor
  const ResumeEditScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Redirect to personal information section
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Replace this redirect page rather than the whole stack, so Back returns to the previous screen.
      context.pushReplacementNamed(AppRouter.resumeEditPersonal);
    });

    // Show loading indicator while redirecting
    return const Scaffold(
      body: Center(
        child: AppLoader(),
      ),
    );
  }
}