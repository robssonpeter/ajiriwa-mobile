import '../../../core/l10n/locale_controller.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../data/payments_api.dart';

/// Pesapal's hosted payment page (card or other mobile money) inside the app.
///
/// Pops with `true` once the server reports the payment as completed, `false` if the user
/// leaves first. Completion is read from the server (polling), not guessed from the page.
class HostedPaymentScreen extends StatefulWidget {
  final String url;
  final String? trackingId;
  final PaymentsApi api;

  const HostedPaymentScreen({super.key, required this.url, required this.trackingId, required this.api});

  @override
  State<HostedPaymentScreen> createState() => _HostedPaymentScreenState();
}

class _HostedPaymentScreenState extends State<HostedPaymentScreen> {
  late final WebViewController _controller;
  Timer? _poll;
  bool _loading = true;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        onPageStarted: (_) => setState(() => _loading = true),
        onPageFinished: (_) => setState(() => _loading = false),
      ))
      ..loadRequest(Uri.parse(widget.url));

    final tracking = widget.trackingId;
    if (tracking != null && tracking.isNotEmpty) {
      _poll = Timer.periodic(const Duration(seconds: 4), (_) => _check(tracking));
    }
  }

  Future<void> _check(String tracking) async {
    if (_finished) return;
    try {
      final status = (await widget.api.cardStatus(tracking)).toLowerCase();
      if (status == 'completed' && mounted && !_finished) {
        _finished = true;
        Navigator.of(context).pop(true);
      }
    } catch (_) {
      // Keep waiting: the next poll may succeed.
    }
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  Future<void> _confirmExit() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.leavePayment),
        content: Text(context.l10n.alreadyPaidNote),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(context.l10n.stay)),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(context.l10n.leave)),
        ],
      ),
    );
    if (leave == true && mounted) Navigator.of(context).pop(false);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExit();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.l10n.securePayment),
          leading: IconButton(icon: const Icon(Icons.close), onPressed: _confirmExit),
        ),
        body: Stack(
          children: [
            WebViewWidget(controller: _controller),
            if (_loading) const LinearProgressIndicator(minHeight: 2),
          ],
        ),
      ),
    );
  }
}
