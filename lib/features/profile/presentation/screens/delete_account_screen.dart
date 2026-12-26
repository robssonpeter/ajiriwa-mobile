import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/locale_controller.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';

/// Deleting the account from the app, as Google Play requires: what goes, that it cannot be undone,
/// a Play subscription to cancel first, then the password (email accounts) and typing DELETE.
class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _working = false;
  bool _showPassword = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  bool get _typedDelete => _confirm.text.trim().toUpperCase() == 'DELETE';

  Future<void> _delete() async {
    setState(() {
      _working = true;
      _error = null;
    });
    final result = await sl<AuthRepository>().deleteAccount(password: _password.text);
    if (!mounted) return;
    result.fold(
      (failure) => setState(() {
        _working = false;
        _error = failure.message;
      }),
      (_) {
        final messenger = ScaffoldMessenger.of(context);
        final done = context.l10n.deleteAccountDone;
        context.read<AuthBloc>().add(AccountDeletedEvent());
        context.go(AppRouter.loginPath);
        messenger.showSnackBar(SnackBar(content: Text(done)));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    Widget point(IconData icon, String text) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(icon, size: 20, color: scheme.error),
            const SizedBox(width: 10),
            Expanded(child: Text(text)),
          ]),
        );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.deleteAccount)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(l10n.deleteAccountTitle, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          point(Icons.person_off_outlined, l10n.deleteAccountWhat),
          point(Icons.history_toggle_off_rounded, l10n.deleteAccountNoUndo),
          point(Icons.subscriptions_outlined, l10n.deleteAccountSubscription),
          const SizedBox(height: 12),
          TextField(
            controller: _password,
            obscureText: !_showPassword,
            enabled: !_working,
            decoration: InputDecoration(
              labelText: l10n.deleteAccountPassword,
              helperText: l10n.deleteAccountPasswordHelp,
              helperMaxLines: 3,
              suffixIcon: IconButton(
                icon: Icon(_showPassword ? Icons.visibility_off : Icons.visibility),
                onPressed: () => setState(() => _showPassword = !_showPassword),
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _confirm,
            enabled: !_working,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(labelText: l10n.deleteAccountTypeDelete, hintText: 'DELETE'),
            onChanged: (_) => setState(() {}),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: TextStyle(color: scheme.error)),
          ],
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _typedDelete && !_working ? _delete : null,
            style: ElevatedButton.styleFrom(backgroundColor: scheme.error, foregroundColor: scheme.onError),
            child: _working
                ? SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: scheme.onError))
                : Text(l10n.deleteAccountButton),
          ),
          const SizedBox(height: 8),
          TextButton(onPressed: _working ? null : () => Navigator.pop(context), child: Text(l10n.cancel)),
        ],
      ),
    );
  }
}
