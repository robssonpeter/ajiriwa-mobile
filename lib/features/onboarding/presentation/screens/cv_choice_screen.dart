import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/navigation/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/step_progress.dart';
import '../../../auth/presentation/bloc/bloc.dart';

/// Step two of sign-up: how to get a CV into the profile.
class CvChoiceScreen extends StatelessWidget {
  const CvChoiceScreen({super.key});

  String _firstName(BuildContext context) {
    final state = context.read<AuthBloc>().state;
    if (state is Authenticated) {
      final parts = state.user.name.trim().split(RegExp(r'\s+'));
      if (parts.isNotEmpty && parts.first.isNotEmpty) return parts.first;
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final name = _firstName(context);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const StepProgress(current: 1),
              const SizedBox(height: 32),
              Text(
                name.isEmpty ? 'Welcome to Ajiriwa' : 'Welcome, $name',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Employers find you through your CV. Choose how you would like to add yours.',
                style: TextStyle(fontSize: 16, height: 1.4, color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 28),
              _ChoiceCard(
                icon: Icons.upload_file_rounded,
                title: 'Upload my CV',
                description: "We read it and fill in your profile for you. You can review everything afterwards.",
                badge: 'Fastest · about 1 minute',
                recommended: true,
                onTap: () => context.push(AppRouter.onboardingUploadPath),
              ),
              const SizedBox(height: 14),
              _ChoiceCard(
                icon: Icons.edit_note_rounded,
                title: "I'll fill it in myself",
                description: "Answer a few simple questions, one section at a time.",
                badge: 'About 5 minutes',
                onTap: () => context.go(AppRouter.resumeEditPath),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.lock_outline, size: 16, color: scheme.onSurfaceVariant),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'Your CV is private until you apply. You can change anything later.',
                      style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () {
                  AppRouter.onboardingSkipped = true;
                  context.goNamed(AppRouter.dashboard);
                },
                child: const Text("I'll do this later"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final String badge;
  final bool recommended;
  final VoidCallback onTap;

  const _ChoiceCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.badge,
    required this.onTap,
    this.recommended = false,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: scheme.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: recommended ? AppTheme.primaryColor : scheme.outlineVariant,
              width: recommended ? 2 : 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: Theme.of(context).colorScheme.secondary, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: TextStyle(fontSize: 14, height: 1.35, color: scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: recommended
                            ? AppTheme.primaryColor.withValues(alpha: 0.12)
                            : scheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        badge,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: recommended ? Theme.of(context).colorScheme.secondary : scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
