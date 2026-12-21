import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/di/injection_container.dart';
import '../../../core/error/exceptions.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/money.dart';
import '../data/payments_api.dart';
import 'hosted_payment_screen.dart';

/// Starts a payment for the chosen [PayMethod]. [phone] is only given for M-Pesa.
typedef StartPayment = Future<PaymentStart> Function(PayMethod method, String? phone);

/// Lets the user pick how to pay and runs the payment. Resolves to true once it is paid.
///
/// Three ways to pay, like the website: an M-Pesa PIN prompt, a hosted page for cards and other
/// mobile money, and the Ajiriwa balance. [confirmPaid] is asked when an M-Pesa answer was lost
/// (a slow network) so a payment that went through is not reported as failed.
Future<bool> showPaymentSheet(
  BuildContext context, {
  required String title,
  String? subtitle,
  required double amount,
  required StartPayment start,
  Future<bool> Function()? confirmPaid,
  bool allowBalance = true,
}) async {
  final paid = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    isDismissible: false,
    enableDrag: false,
    builder: (_) => _PaymentSheet(
      title: title,
      subtitle: subtitle,
      amount: amount,
      start: start,
      confirmPaid: confirmPaid,
      allowBalance: allowBalance,
      api: sl<PaymentsApi>(),
    ),
  );
  return paid == true;
}

enum _Step { choose, mpesaPhone, working, mpesaUnconfirmed, done }

class _PaymentSheet extends StatefulWidget {
  final String title;
  final String? subtitle;
  final double amount;
  final StartPayment start;
  final Future<bool> Function()? confirmPaid;
  final bool allowBalance;
  final PaymentsApi api;

  const _PaymentSheet({
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.start,
    required this.confirmPaid,
    required this.allowBalance,
    required this.api,
  });

  @override
  State<_PaymentSheet> createState() => _PaymentSheetState();
}

class _PaymentSheetState extends State<_PaymentSheet> {
  static const _phoneKey = 'mpesa_phone';

  final _phone = TextEditingController();
  _Step _step = _Step.choose;
  String? _error;
  String _workingText = 'Starting your payment…';
  double? _balance;

  @override
  void initState() {
    super.initState();
    _restorePhone();
    if (widget.allowBalance) {
      widget.api.balance().then((value) {
        if (mounted) setState(() => _balance = value);
      });
    }
  }

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  Future<void> _restorePhone() async {
    try {
      final saved = (await SharedPreferences.getInstance()).getString(_phoneKey);
      if (saved != null && mounted) _phone.text = saved;
    } catch (_) {}
  }

  Future<void> _rememberPhone() async {
    try {
      await (await SharedPreferences.getInstance()).setString(_phoneKey, _phone.text.trim());
    } catch (_) {}
  }

  void _finish() {
    setState(() => _step = _Step.done);
    Future<void>.delayed(const Duration(milliseconds: 1300), () {
      if (mounted) Navigator.of(context).pop(true);
    });
  }

  void _fail(Object error) {
    setState(() {
      _step = _Step.choose;
      _error = error is ServerException
          ? error.message
          : error is NetworkException
              ? error.message
              : 'The payment could not be completed. Please try again.';
    });
  }

  Future<void> _payBalance() async {
    setState(() {
      _error = null;
      _step = _Step.working;
      _workingText = 'Paying from your balance…';
    });
    try {
      final result = await widget.start(PayMethod.balance, null);
      result.completed ? _finish() : _fail(ServerException('Your balance payment was not confirmed.'));
    } catch (e) {
      _fail(e);
    }
  }

  Future<void> _payCard() async {
    setState(() {
      _error = null;
      _step = _Step.working;
      _workingText = 'Opening the secure payment page…';
    });
    try {
      final result = await widget.start(PayMethod.card, null);
      if (result.completed) return _finish();
      final url = result.redirectUrl;
      if (url == null) throw ServerException('The payment page could not be opened.');
      if (!mounted) return;
      final ok = await Navigator.of(context).push<bool>(MaterialPageRoute(
        builder: (_) => HostedPaymentScreen(url: url, trackingId: result.trackingId, api: widget.api),
      ));
      if (!mounted) return;
      if (ok == true) {
        _finish();
      } else {
        // The user may have paid and closed the page: ask the server before giving up.
        final paid = await widget.confirmPaid?.call() ?? false;
        if (!mounted) return;
        paid ? _finish() : setState(() => _step = _Step.choose);
      }
    } catch (e) {
      if (mounted) _fail(e);
    }
  }

  Future<void> _payMpesa() async {
    final phone = _phone.text.trim();
    if (phone.replaceAll(RegExp(r'\D'), '').length < 9) {
      setState(() => _error = 'Enter your M-Pesa phone number, for example 0712 345 678.');
      return;
    }
    await _rememberPhone();
    setState(() {
      _error = null;
      _step = _Step.working;
      _workingText = 'Check your phone and enter your M-Pesa PIN…';
    });
    try {
      final result = await widget.start(PayMethod.mpesa, phone);
      if (!mounted) return;
      result.completed ? _finish() : _fail(ServerException(result.message ?? 'The payment was not confirmed.'));
    } on NetworkException {
      // The answer may have been lost on the way back even though the customer paid.
      if (mounted) setState(() => _step = _Step.mpesaUnconfirmed);
    } catch (e) {
      if (mounted) {
        _fail(e);
        setState(() => _step = _Step.mpesaPhone);
      }
    }
  }

  Future<void> _recheck() async {
    setState(() {
      _step = _Step.working;
      _workingText = 'Checking your payment…';
    });
    final paid = await widget.confirmPaid?.call() ?? false;
    if (!mounted) return;
    paid ? _finish() : setState(() => _step = _Step.mpesaUnconfirmed);
  }

  bool get _canClose => _step != _Step.working && _step != _Step.done;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return PopScope(
      canPop: _canClose,
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(widget.title, style: Theme.of(context).textTheme.titleMedium)),
                    if (_canClose)
                      IconButton(
                        icon: const Icon(Icons.close),
                        tooltip: 'Close',
                        onPressed: () => Navigator.of(context).pop(false),
                      ),
                  ],
                ),
                if (widget.subtitle != null)
                  Text(widget.subtitle!, style: TextStyle(color: scheme.onSurfaceVariant, height: 1.35)),
                const SizedBox(height: 8),
                Text(
                  formatTzs(widget.amount),
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.secondary),
                ),
                const SizedBox(height: 16),
                ..._body(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _body(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    switch (_step) {
      case _Step.choose:
        final balance = _balance;
        final enough = balance != null && balance >= widget.amount;
        return [
          if (_error != null) _errorBox(_error!),
          _MethodTile(
            icon: Icons.phone_android,
            title: 'M-Pesa',
            subtitle: 'Get a payment prompt on your phone',
            onTap: () => setState(() {
              _error = null;
              _step = _Step.mpesaPhone;
            }),
          ),
          const SizedBox(height: 10),
          _MethodTile(
            icon: Icons.credit_card,
            title: 'Card or other mobile money',
            subtitle: 'Visa, Mastercard and other mobile money services',
            onTap: _payCard,
          ),
          if (widget.allowBalance && balance != null && balance > 0) ...[
            const SizedBox(height: 10),
            _MethodTile(
              icon: Icons.account_balance_wallet_outlined,
              title: 'Ajiriwa balance',
              subtitle: enough ? 'Available: ${formatTzs(balance)}' : 'Not enough: you have ${formatTzs(balance)}',
              onTap: enough ? _payBalance : null,
            ),
          ],
        ];

      case _Step.mpesaPhone:
        return [
          if (_error != null) _errorBox(_error!),
          TextField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'M-Pesa phone number',
              hintText: '0712 345 678',
              helperText: "We'll send a payment request to this number.",
              prefixIcon: Icon(Icons.phone_outlined),
            ),
            onSubmitted: (_) => _payMpesa(),
          ),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: _payMpesa, child: Text('Pay ${formatTzs(widget.amount)}')),
          TextButton(
            onPressed: () => setState(() {
              _error = null;
              _step = _Step.choose;
            }),
            child: const Text('Choose another way to pay'),
          ),
        ];

      case _Step.working:
        return [
          const SizedBox(height: 12),
          const Center(child: CircularProgressIndicator()),
          const SizedBox(height: 16),
          Text(_workingText, textAlign: TextAlign.center, style: TextStyle(color: scheme.onSurfaceVariant)),
          const SizedBox(height: 12),
        ];

      case _Step.mpesaUnconfirmed:
        return [
          Text(
            "We haven't heard back yet. If you entered your PIN, your payment will be applied in a moment.",
            style: TextStyle(color: scheme.onSurfaceVariant, height: 1.4),
          ),
          const SizedBox(height: 16),
          if (widget.confirmPaid != null)
            ElevatedButton(onPressed: _recheck, child: const Text("I've paid, check again")),
          TextButton(
            onPressed: () => setState(() => _step = _Step.mpesaPhone),
            child: const Text('Try again'),
          ),
        ];

      case _Step.done:
        return [
          const SizedBox(height: 8),
          const Center(child: Icon(Icons.check_circle_rounded, size: 64, color: AppTheme.primaryColor)),
          const SizedBox(height: 12),
          Text('Payment received', textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
        ];
    }
  }

  Widget _errorBox(String text) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.error.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: scheme.error, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: TextStyle(color: scheme.error, height: 1.3))),
        ],
      ),
    );
  }
}

class _MethodTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  const _MethodTile({required this.icon, required this.title, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final enabled = onTap != null;

    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: Material(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: scheme.secondary),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                      const SizedBox(height: 2),
                      Text(subtitle, style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant)),
                    ],
                  ),
                ),
                if (enabled) Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
