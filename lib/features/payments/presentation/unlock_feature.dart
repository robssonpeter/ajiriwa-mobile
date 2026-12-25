import '../../../core/l10n/locale_controller.dart';
import 'package:flutter/material.dart';

import '../../../core/config/app_config.dart';
import '../../../core/di/injection_container.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/money.dart';
import '../data/payments_api.dart';
import '../data/store_billing.dart';
import 'payment_sheet.dart';
import 'upgrade_access.dart';
import '../../../core/analytics/activity_tracker.dart';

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
  // What the person can still do when nothing is sold here (a store build, or payments switched off):
  // shown on the sheet so it is not a dead end. [fallbackLabel] is the button that closes it.
  String? fallbackHint,
  String? fallbackLabel,
  // Why the offer is shown, when it is not simply "not in your plan" (the server's own words,
  // e.g. the free rewrites of a bought cover letter are used up)
  String? reason,
  PaymentsApi? api,
  AppConfig? config,
  StoreBilling? billing,
}) async {
  final appConfig = config ?? sl<AppConfig>();

  switch (appConfig.paymentMode) {
    case PaymentMode.hidden:
      // Nothing is sold in the app: say so plainly, with no price, button or link.
      await _showInfo(context, featureName: featureName, fallbackHint: fallbackHint, fallbackLabel: fallbackLabel);
      return false;
    case PaymentMode.web:
      await _showInfo(context, featureName: featureName, onUpgradeOnWeb: () => openWebUpgrade(context, config: appConfig), fallbackHint: fallbackHint);
      return false;
    case PaymentMode.store:
      return _offerStorePurchase(
        context,
        onSeePlans: onSeePlans,
        featureKey: featureKey,
        featureName: featureName,
        jobId: jobId,
        reason: reason,
        fallbackHint: fallbackHint,
        fallbackLabel: fallbackLabel,
        api: api,
        config: appConfig,
        billing: billing,
      );
    case PaymentMode.inApp:
      break;
  }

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
    builder: (ctx) => _UnlockOffer(featureName: featureName, price: price, reason: reason),
  );
  // Which locked features people meet, and what they do about it (Admin > App Activity).
  ActivityTracker.instance.track('unlock_offer', props: {'feature': featureKey, 'choice': choice?.name ?? 'dismissed'});
  if (choice == null) return false;

  if (choice == _Choice.seePlans) {
    onSeePlans();
    return false;
  }
  if (!context.mounted || price == null) return false;

  final paid = await showPaymentSheet(
    context,
    title: context.l10n.unlockFeature(featureName),
    subtitle: jobId != null ? context.l10n.payOnceForJob : context.l10n.payOnce,
    amount: price,
    start: (method, phone) => payments.buyFeature(featureKey, method, jobId: jobId, phone: phone),
    confirmPaid: () async => (await payments.quote(featureKey, jobId: jobId)).owned,
  );
  ActivityTracker.instance.track('unlock_paid', props: {'feature': featureKey, 'paid': paid});
  return paid;
}

/// "This isn't in your plan", for modes where the app does not sell anything itself. With
/// [onUpgradeOnWeb] it also offers the website; without it there is nothing to tap but OK.
Future<void> _showInfo(
  BuildContext context, {
  required String featureName,
  VoidCallback? onUpgradeOnWeb,
  String? fallbackHint,
  String? fallbackLabel,
}) {
  return showModalBottomSheet<void>(
    context: context,
    builder: (ctx) {
      final scheme = Theme.of(ctx).colorScheme;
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
                  child: Icon(Icons.lock_outline_rounded, size: 30, color: scheme.secondary),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                context.l10n.featureNotSwitchedOn(featureName),
                textAlign: TextAlign.center,
                style: Theme.of(ctx).textTheme.titleMedium,
              ),
              if (fallbackHint != null) ...[
                const SizedBox(height: 8),
                Text(fallbackHint,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: scheme.onSurfaceVariant, height: 1.4)),
              ],
              const SizedBox(height: 20),
              if (onUpgradeOnWeb != null) ...[
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    onUpgradeOnWeb();
                  },
                  child: Text(context.l10n.upgradeOnWebsite),
                ),
                const SizedBox(height: 10),
                OutlinedButton(onPressed: () => Navigator.pop(ctx), child: Text(context.l10n.notNow)),
              ] else
                ElevatedButton(onPressed: () => Navigator.pop(ctx), child: Text(fallbackLabel ?? context.l10n.ok)),
            ],
          ),
        ),
      );
    },
  );
}

class _UnlockOffer extends StatelessWidget {
  final String featureName;
  final double? price;
  final String? reason;

  /// The store's own price text ("TSh 500"), shown instead of [price] for a store purchase.
  final String? priceLabel;

  /// Plans are not sold through the store yet, so the store offer has no plans button.
  final bool showPlans;

  const _UnlockOffer({required this.featureName, required this.price, this.reason, this.priceLabel, this.showPlans = true});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SafeArea(
      child: SingleChildScrollView(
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
              context.l10n.featureNeedsUpgrade(featureName),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              reason ??
                  (price == null && priceLabel == null
                      ? context.l10n.notIncluded
                      : context.l10n.notIncludedPayOnce),
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.onSurfaceVariant, height: 1.4),
            ),
            const SizedBox(height: 20),
            if (price != null || priceLabel != null) ...[
              ElevatedButton(
                onPressed: () => Navigator.pop(context, _Choice.payOnce),
                child: Text(context.l10n.payAmountOnce(priceLabel ?? formatTzs(price!))),
              ),
              const SizedBox(height: 10),
            ],
            if (showPlans)
              OutlinedButton(
                onPressed: () => Navigator.pop(context, _Choice.seePlans),
                child: Text(context.l10n.seeSubscriptionPlans),
              ),
          ],
        ),
      ),
    );
  }
}

/// Google Play purchase of a feature sold once (store builds, "store" mode). The price is the
/// store's, in the person's currency; the server unlocks it once Google confirms the payment.
/// "See plans" leads to the plans, sold as Google Play subscriptions.
Future<bool> _offerStorePurchase(
  BuildContext context, {
  required VoidCallback onSeePlans,
  required String featureKey,
  required String featureName,
  int? jobId,
  String? reason,
  String? fallbackHint,
  String? fallbackLabel,
  PaymentsApi? api,
  required AppConfig config,
  StoreBilling? billing,
}) async {
  final payments = api ?? sl<PaymentsApi>();
  final store = billing ?? sl<StoreBilling>();

  // Bought already (on the website, or a purchase still unspent): nothing to sell.
  try {
    if ((await payments.quote(featureKey, jobId: jobId)).owned) return true;
  } catch (_) {
    // Carry on: the server checks again before any charge.
  }

  final productId = config.storeProductFor(featureKey);
  final product = productId == null ? null : await store.product(productId);
  if (!context.mounted) return false;
  if (product == null) {
    // The store does not sell this (or Play is unavailable): as when nothing is sold here.
    await _showInfo(context, featureName: featureName, fallbackHint: fallbackHint, fallbackLabel: fallbackLabel);
    return false;
  }

  final choice = await showModalBottomSheet<_Choice>(
    context: context,
    builder: (ctx) => _UnlockOffer(
      featureName: featureName,
      price: null,
      priceLabel: product.price,
      reason: reason,
      // Plans are Google Play subscriptions too
      showPlans: true,
    ),
  );
  if (choice == _Choice.seePlans) {
    onSeePlans();
    return false;
  }
  if (choice != _Choice.payOnce || !context.mounted) return false;

  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;
  messenger.showSnackBar(SnackBar(content: Text(l10n.paymentStarting)));
  final outcome = await store.buy(featureKey: featureKey, jobId: jobId);
  messenger.hideCurrentSnackBar();
  switch (outcome) {
    case StoreOutcome.granted:
      messenger.showSnackBar(SnackBar(content: Text(l10n.paymentReceived), backgroundColor: Colors.green));
      return true;
    case StoreOutcome.alreadyOwned:
      return true;
    case StoreOutcome.pending:
      messenger.showSnackBar(SnackBar(content: Text(l10n.paymentPending)));
      return false;
    case StoreOutcome.cancelled:
      return false;
    case StoreOutcome.failed:
      messenger.showSnackBar(SnackBar(content: Text(l10n.paymentFailedTryAgain), backgroundColor: Colors.red));
      return false;
  }
}
