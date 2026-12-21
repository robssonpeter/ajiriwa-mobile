import 'dart:io' show Platform;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/navigation/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/step_progress.dart';
import '../bloc/bloc.dart';

/// Sign-up in two short steps: who you are, then how you sign in.
///
/// Everyone who signs up in the app is a job seeker, so there is no role question: the
/// account is created as a candidate and the next stop is building the CV.
class RegisterScreen extends StatefulWidget {
  /// Constructor
  const RegisterScreen({Key? key}) : super(key: key);

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _basicsKey = GlobalKey<FormState>();
  final _secureKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isLoading = false;
  int _step = 0;

  @override
  void dispose() {
    for (final recognizer in _recognizers.values) {
      recognizer.dispose();
    }
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String get _firstName {
    final parts = _nameController.text.trim().split(RegExp(r'\s+'));
    return parts.isEmpty ? '' : parts.first;
  }

  /// 0712 345 678 -> +255712345678. Numbers already in international form are kept.
  String _normalizePhone(String input) {
    var digits = input.replaceAll(RegExp(r'[^\d+]'), '');
    if (digits.startsWith('+')) return digits;
    if (digits.startsWith('00')) return '+${digits.substring(2)}';
    if (digits.startsWith('0')) digits = digits.substring(1);
    if (digits.startsWith('255')) return '+$digits';
    return '+255$digits';
  }

  /// 0 (empty) to 4 (strong).
  int _passwordStrength(String value) {
    if (value.isEmpty) return 0;
    var score = 0;
    if (value.length >= 8) score++;
    if (value.length >= 12) score++;
    if (RegExp(r'[A-Z]').hasMatch(value) && RegExp(r'[a-z]').hasMatch(value)) score++;
    if (RegExp(r'\d').hasMatch(value) && RegExp(r'[^A-Za-z0-9]').hasMatch(value)) score++;
    return score.clamp(1, 4);
  }

  void _next() {
    if (_basicsKey.currentState?.validate() ?? false) {
      FocusScope.of(context).unfocus();
      setState(() => _step = 1);
    }
  }

  void _back() {
    if (_step == 1) {
      setState(() => _step = 0);
    } else {
      context.goNamed(AppRouter.login);
    }
  }

  void _submit() {
    if (!(_secureKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    context.read<AuthBloc>().add(
          RegisterEvent(
            name: _nameController.text.trim(),
            email: _emailController.text.trim(),
            phone: _normalizePhone(_phoneController.text),
            password: _passwordController.text,
          ),
        );
  }

  Future<void> _open(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication) && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the link')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthLoading) {
          setState(() => _isLoading = true);
        } else if (state is Authenticated) {
          setState(() => _isLoading = false);
          // The router sends a brand-new profile on to CV setup.
          context.goNamed(AppRouter.dashboard);
        } else if (state is AuthError) {
          setState(() {
            _isLoading = false;
            // A problem with the email belongs on the first step.
            if (state.message.toLowerCase().contains('email')) _step = 0;
          });
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
        } else {
          setState(() => _isLoading = false);
        }
      },
      child: PopScope(
        canPop: _step == 0,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _back();
        },
        child: Scaffold(
          appBar: AppBar(
            leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: _back),
            shape: const Border(),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const StepProgress(current: 0),
                    const SizedBox(height: 28),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: _step == 0 ? _buildBasics(context) : _buildSecure(context),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBasics(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Form(
      key: _basicsKey,
      child: Column(
        key: const ValueKey('basics'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Create your account', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 6),
          Text(
            'Find and apply for jobs faster. It takes about a minute.',
            style: TextStyle(fontSize: 15, color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 24),
          _buildSocialButtons(),
          const SizedBox(height: 20),
          Row(
            children: [
              const Expanded(child: Divider()),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text('or use your email', style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13)),
              ),
              const Expanded(child: Divider()),
            ],
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _nameController,
            keyboardType: TextInputType.name,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.name],
            decoration: const InputDecoration(
              labelText: 'Full name',
              prefixIcon: Icon(Icons.person_outline),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) return 'Please enter your name';
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.email],
            decoration: const InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(Icons.email_outlined),
            ),
            onFieldSubmitted: (_) => _next(),
            validator: (value) {
              final email = value?.trim() ?? '';
              if (email.isEmpty) return 'Please enter your email';
              if (!RegExp(r'^[\w\-.+]+@([\w-]+\.)+[\w-]{2,}$').hasMatch(email)) {
                return 'Please enter a valid email';
              }
              return null;
            },
          ),
          const SizedBox(height: 28),
          ElevatedButton(onPressed: _next, child: const Text('Continue')),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('Already have an account?', style: TextStyle(color: scheme.onSurfaceVariant)),
              TextButton(
                onPressed: () => context.goNamed(AppRouter.login),
                child: const Text('Sign in'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSecure(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final name = _firstName;
    final strength = _passwordStrength(_passwordController.text);
    const strengthLabels = ['', 'Too weak', 'Okay', 'Good', 'Strong'];
    final strengthColors = [
      scheme.outlineVariant,
      Colors.red.shade400,
      Colors.orange,
      Colors.lightGreen.shade600,
      AppTheme.primaryColor,
    ];

    return Form(
      key: _secureKey,
      child: Column(
        key: const ValueKey('secure'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            name.isEmpty ? 'Almost there' : 'Nice to meet you, $name',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 6),
          Text(
            'Add your phone number and choose a password.',
            style: TextStyle(fontSize: 15, color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 24),
          TextFormField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.telephoneNumber],
            decoration: const InputDecoration(
              labelText: 'Phone number',
              hintText: '0712 345 678',
              helperText: 'Employers use this to reach you.',
              prefixIcon: Icon(Icons.phone_outlined),
            ),
            validator: (value) {
              final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
              if (digits.isEmpty) return 'Please enter your phone number';
              if (digits.length < 9) return 'That number looks too short';
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _passwordController,
            obscureText: !_isPasswordVisible,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.newPassword],
            decoration: InputDecoration(
              labelText: 'Password',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                icon: Icon(_isPasswordVisible ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
              ),
            ),
            onChanged: (_) => setState(() {}),
            onFieldSubmitted: (_) => _submit(),
            validator: (value) {
              if (value == null || value.isEmpty) return 'Please choose a password';
              if (value.length < 8) return 'Use at least 8 characters';
              return null;
            },
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (var i = 1; i <= 4; i++) ...[
                if (i > 1) const SizedBox(width: 4),
                Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    height: 4,
                    decoration: BoxDecoration(
                      color: i <= strength ? strengthColors[strength] : scheme.outlineVariant,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ],
              SizedBox(
                width: 72,
                child: Text(
                  strengthLabels[strength],
                  textAlign: TextAlign.end,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: strengthColors[strength]),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _isLoading ? null : _submit,
            style: ElevatedButton.styleFrom(
              disabledBackgroundColor: AppTheme.primaryColor.withValues(alpha: 0.7),
              disabledForegroundColor: Colors.white,
            ),
            child: _isLoading
                ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                  )
                : const Text('Create account'),
          ),
          const SizedBox(height: 16),
          Text.rich(
            TextSpan(
              style: TextStyle(fontSize: 12.5, color: scheme.onSurfaceVariant, height: 1.4),
              children: [
                const TextSpan(text: 'By creating an account you agree to our '),
                TextSpan(
                  text: 'Terms',
                  style: TextStyle(color: Theme.of(context).colorScheme.secondary, fontWeight: FontWeight.w700),
                  recognizer: _link('https://www.ajiriwa.net/terms-of-service'),
                ),
                const TextSpan(text: ' and '),
                TextSpan(
                  text: 'Privacy Policy',
                  style: TextStyle(color: Theme.of(context).colorScheme.secondary, fontWeight: FontWeight.w700),
                  recognizer: _link('https://www.ajiriwa.net/privacy-policy'),
                ),
                const TextSpan(text: '.'),
              ],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSocialButtons() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedButton.icon(
          icon: Image.asset(
            'assets/images/google_logo.png',
            height: 20,
            width: 20,
            errorBuilder: (_, __, ___) => const Icon(Icons.g_mobiledata, size: 22),
          ),
          label: const Text('Continue with Google'),
          onPressed: () => context.read<AuthBloc>().add(LoginWithGoogleEvent()),
          style: OutlinedButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.onSurface,
            side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
          ),
        ),
        if (Platform.isIOS) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            icon: const Icon(Icons.apple, size: 22),
            label: const Text('Continue with Apple'),
            onPressed: () => context.read<AuthBloc>().add(LoginWithAppleEvent()),
            style: OutlinedButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.onSurface,
              side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
            ),
          ),
        ],
      ],
    );
  }

  // Link recognisers must be disposed with the widget; keep them so rebuilds reuse them.
  final Map<String, TapGestureRecognizer> _recognizers = {};

  TapGestureRecognizer _link(String url) =>
      _recognizers.putIfAbsent(url, () => TapGestureRecognizer()..onTap = () => _open(url));
}
