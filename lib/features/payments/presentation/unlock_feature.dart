import 'package:flutter/material.dart';

import '../../../core/di/injection_container.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/money.dart';
import '../data/payments_api.dart';
import 'payment_sheet.dart';

/// What the user chose on the unlock offer.
enum _Choice { payOnce, seePlans }

/// A feature is locked behind a plan: offer to buy it once, or to see the plans.
///
/// [featureKey] is the server's name for the feature (`allow_cv_optimizations`,
/// `cover_letter_assistance`, `pre_application_analysis`). [jobId] is required for features that
/// are bought per job. Resolves to true once the feature is unlocked, so the caller can carry on
/// with what the user was doing.
Future<bool> offerFeatureUnlock(
  BuildContext context, {
  required String featureKey,
  required String featureName,
  int? jobId,
  required VoidCallback onSeePlans,
  PaymentsApi? api,
}) async {
  final payments = api ?? sl<PaymentsApi>();

  UnlockQuote quote;
  try {
    quote = await payments.quote(featureKey, jobId: jobId);
  } catch (_) {
    // No price available (offline, or the server cannot sell this on its own): the plans are
    // still a way forward, so offer those rather than a dead end.
    quote = const UnlockQuote(buyable: false, owned: false);
  }
  if (quote.owned) return true;
  if (!context.mounted) return false;

  final price = quote.buyable ? quote.price : null;
  final choice = await showModalBottomSheet<_Choice>(
    context: context,
    builder: (ctx) => _UnlockOffer(featureName: featureName, price: price),
  );
  if (choice == null) return false;

  if (choice == _Choice.seePlans) {
    onSeePlans();
    return false;
  }
  if (!context.mounted || price == null) return false;

  return showPaymentSheet(
    context,
    title: 'Unlock $featureName',
    subtitle: jobId != null ? 'Pay once for this job. No subscription needed.' : 'Pay once. No subscription needed.',
    amount: price,
    start: (method, phone) => payments.buyFeature(featureKey, method, jobId: jobId, phone: phone),
    confirmPaid: () async => (await payments.quote(featureKey, jobId: jobId)).owned,
  );
}

class _UnlockOffer extends StatelessWidget {
  final String featureName;
  final double? price;

  const _UnlockOffer({required this.featureName, required this.price});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.lock_open_rounded, size: 30, color: scheme.secondary),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              '$featureName needs an upgrade',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              price == null
                  ? "It isn't included in your current plan."
                  : "It isn't included in your current plan. You can pay for just this one use, or get a plan.",
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.onSurfaceVariant, height: 1.4),
            ),
            const SizedBox(height: 20),
            if (price != null) ...[
              ElevatedButton(
                onPressed: () => Navigator.pop(context, _Choice.payOnce),
                child: Text('Pay ${formatTzs(price!)} once'),
              ),
              const SizedBox(height: 10),
            ],
            OutlinedButton(
              onPressed: () => Navigator.pop(context, _Choice.seePlans),
              child: const Text('See subscription plans'),
            ),
          ],
        ),
      ),
    );
  }
}
