import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/bloc/auth_state.dart';
import '../l10n/locale_controller.dart';
import '../navigation/app_router.dart';

/// Whether someone is signed in. Guests can browse jobs but not apply, save or use their profile.
bool isSignedIn(BuildContext context) => context.read<AuthBloc>().state is Authenticated;

/// Asks a guest to sign in (or create an account) before doing something that needs one.
Future<void> showSignInRequired(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(ctx.l10n.signInToContinue),
      content: Text(ctx.l10n.signInToContinueMessage),
      actions: [
        TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(ctx.l10n.notNow)),
        TextButton(
          onPressed: () {
            Navigator.of(ctx).pop();
            context.go(AppRouter.registerPath);
          },
          child: Text(ctx.l10n.createAccount),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.of(ctx).pop();
            context.go(AppRouter.loginPath);
          },
          style: ElevatedButton.styleFrom(minimumSize: const Size(0, 44)),
          child: Text(ctx.l10n.signIn),
        ),
      ],
    ),
  );
}

/// The bar guests see in place of the tab bar: a way in, always in reach.
class GuestBar extends StatelessWidget {
  const GuestBar({super.key});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => context.go(AppRouter.registerPath),
                  style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
                  child: Text(context.l10n.createAccount),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => context.go(AppRouter.loginPath),
                  style: ElevatedButton.styleFrom(minimumSize: const Size(0, 48)),
                  child: Text(context.l10n.signIn),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
