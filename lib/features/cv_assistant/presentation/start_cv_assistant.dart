import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/locale_controller.dart';
import '../../../core/navigation/app_router.dart';
import '../../auth/presentation/bloc/auth_bloc.dart';
import '../../auth/presentation/bloc/auth_state.dart';

/// Starts the CV assistant for someone who already has a profile. Saving its CV replaces the work,
/// education, skills and languages in the profile, so anyone with something there is asked first.
Future<void> startCvAssistant(BuildContext context) async {
  final auth = context.read<AuthBloc>().state;
  final completion = auth is Authenticated ? (auth.user.candidateDetails?['profile_completion'] as num? ?? 0).toInt() : 0;

  // A profile still at its sign-up default (10) has nothing to lose.
  if (completion > 10) {
    final go = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.l10n.cvaReplaceTitle),
        content: Text(ctx.l10n.cvaReplaceMessage),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(ctx.l10n.cancel)),
          FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: Text(ctx.l10n.cvaNext)),
        ],
      ),
    );
    if (go != true || !context.mounted) return;
  }
  context.push(AppRouter.onboardingAssistantPath);
}
