import 'dart:async';
import 'dart:io' show Platform;

import 'package:dio/dio.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';

import '../../../core/network/api_client.dart';
import '../../../core/utils/app_logger.dart';

/// How a store purchase ended.
enum StoreOutcome {
  /// Paid and confirmed by the server: the feature is unlocked.
  granted,

  /// The person already had it; nothing was charged.
  alreadyOwned,

  /// Paid in a way that completes later (e.g. cash at a shop). Unlocked when it does.
  pending,

  /// Closed the store's payment sheet.
  cancelled,

  /// The store or the server said no, or could not be reached.
  failed,
}

/// The parts of the store plugin this uses, so tests can stand in for Google Play.
abstract class BillingPlatform {
  Stream<List<PurchaseDetails>> get purchaseStream;
  Future<bool> isAvailable();
  Future<ProductDetailsResponse> queryProductDetails(Set<String> ids);
  Future<bool> buyConsumable({required PurchaseParam purchaseParam, bool autoConsume});
  Future<bool> buyNonConsumable({required PurchaseParam purchaseParam});
  Future<void> completePurchase(PurchaseDetails purchase);
  Future<void> restorePurchases();
}

class PluginBillingPlatform implements BillingPlatform {
  final InAppPurchase _iap;
  PluginBillingPlatform([InAppPurchase? iap]) : _iap = iap ?? InAppPurchase.instance;

  @override
  Stream<List<PurchaseDetails>> get purchaseStream => _iap.purchaseStream;
  @override
  Future<bool> isAvailable() => _iap.isAvailable();
  @override
  Future<ProductDetailsResponse> queryProductDetails(Set<String> ids) => _iap.queryProductDetails(ids);
  @override
  Future<bool> buyConsumable({required PurchaseParam purchaseParam, bool autoConsume = true}) =>
      _iap.buyConsumable(purchaseParam: purchaseParam, autoConsume: autoConsume);
  @override
  Future<bool> buyNonConsumable({required PurchaseParam purchaseParam}) =>
      _iap.buyNonConsumable(purchaseParam: purchaseParam);
  @override
  Future<void> completePurchase(PurchaseDetails purchase) => _iap.completePurchase(purchase);
  @override
  Future<void> restorePurchases() => _iap.restorePurchases();
}

/// A plan's billing period as Google Play sells it (one base plan of the plan's subscription).
class StorePlanOffer {
  final int planId;

  /// weekly | monthly | annual
  final String cycle;
  final String basePlanId;

  /// Google's price text in the person's currency ("TSh 5,000").
  final String priceLabel;
  final ProductDetails details;

  const StorePlanOffer({
    required this.planId,
    required this.cycle,
    required this.basePlanId,
    required this.priceLabel,
    required this.details,
  });
}

/// One-off purchases and plan subscriptions through Google Play Billing, confirmed by the server.
///
/// The server starts each purchase (same checks as M-Pesa) and gives a signed reference, which
/// rides on the Google purchase as its account id. Every purchase Google reports is sent to the
/// server, which checks it with Google and unlocks the feature; only then is it completed here.
/// One that could not be confirmed (no network, app closed) is not completed, so Google offers it
/// again: [start] asks for those at launch. One the server refuses is never completed, so Google
/// refunds it after three days.
class StoreBilling {
  final ApiClient api;
  final BillingPlatform store;
  final Duration timeout;

  /// 'android' (Google Play) or 'ios' (App Store, StoreKit 2).
  final String platform;

  StoreBilling({
    required this.api,
    BillingPlatform? store,
    this.timeout = const Duration(minutes: 10),
    String? platform,
  })  : store = store ?? PluginBillingPlatform(),
        platform = platform ?? (Platform.isIOS ? 'ios' : 'android');

  bool get _ios => platform == 'ios';

  /// The store's purchase options with our reference attached: Google's obfuscated account id,
  /// or Apple's appAccountToken (the server gives a UUID for iOS).
  PurchaseParam _param(ProductDetails details, String reference) => _ios
      ? PurchaseParam(productDetails: details, applicationUserName: reference)
      : GooglePlayPurchaseParam(productDetails: details, applicationUserName: reference);

  StreamSubscription<List<PurchaseDetails>>? _subscription;
  final Map<String, Completer<StoreOutcome>> _waiting = {};
  final Map<String, ProductDetails> _products = {};

  /// Store subscription products (plan_<id>), so their purchases go to the subscription endpoint.
  final Set<String> _subscriptionProducts = {};

  /// The signed account reference the server gives for this user's subscriptions.
  String? _subscriptionReference;

  /// Listens for purchases and delivers any that were paid but not yet confirmed.
  Future<void> start() async {
    if (_subscription != null) return;
    _subscription = store.purchaseStream.listen(_onPurchases, onError: (Object e) {
      appLogger.w('Store purchase stream error: $e');
    });
    try {
      if (await store.isAvailable()) await store.restorePurchases();
    } catch (e) {
      appLogger.w('Could not ask the store for unfinished purchases: $e');
    }
  }

  /// The product as the store sells it (with its price in the person's currency), or null.
  Future<ProductDetails?> product(String productId) async {
    final known = _products[productId];
    if (known != null) return known;
    try {
      if (!await store.isAvailable()) return null;
      final response = await store.queryProductDetails({productId});
      for (final p in response.productDetails) {
        _products[p.id] = p;
      }
    } catch (e) {
      appLogger.w('Store product $productId unavailable: $e');
    }
    return _products[productId];
  }

  /// The plans sold in the store, by plan id, each with its billing periods at Google's prices.
  /// Null when Google Play or the server cannot be reached.
  Future<Map<int, List<StorePlanOffer>>?> planOffers() async {
    // Plans are Google Play subscriptions only for now; App Store subscriptions come later.
    if (_ios) return {};
    final Map<String, dynamic> body;
    try {
      final response = await api.dio.get<dynamic>('/store/plans');
      body = Map<String, dynamic>.from(response.data as Map);
    } catch (e) {
      appLogger.w('Store plans unavailable: $e');
      return null;
    }
    _subscriptionReference = body['reference']?.toString();
    final plans = (body['plans'] as List? ?? const []).whereType<Map>().toList();
    // product id -> (plan id, base plan id -> cycle)
    final wanted = <String, (int, Map<String, String>)>{};
    for (final plan in plans) {
      final productId = plan['product_id']?.toString();
      final planId = int.tryParse('${plan['plan_id']}');
      final basePlans = plan['base_plans'];
      if (productId == null || planId == null || basePlans is! Map) continue;
      wanted[productId] = (planId, {for (final e in basePlans.entries) e.value.toString(): e.key.toString()});
    }
    _subscriptionProducts.addAll(wanted.keys);
    if (wanted.isEmpty) return {};

    try {
      if (!await store.isAvailable()) return null;
      final response = await store.queryProductDetails(wanted.keys.toSet());
      final offers = <int, List<StorePlanOffer>>{};
      for (final details in response.productDetails.whereType<GooglePlayProductDetails>()) {
        final index = details.subscriptionIndex;
        final all = details.productDetails.subscriptionOfferDetails;
        final known = wanted[details.id];
        if (index == null || all == null || index >= all.length || known == null) continue;
        final offer = all[index];
        // The base plan itself, not a promotional offer on it
        if (offer.offerId != null) continue;
        final cycle = known.$2[offer.basePlanId];
        if (cycle == null) continue;
        (offers[known.$1] ??= []).add(StorePlanOffer(
          planId: known.$1,
          cycle: cycle,
          basePlanId: offer.basePlanId,
          priceLabel: details.price,
          details: details,
        ));
      }
      const order = ['weekly', 'monthly', 'annual'];
      for (final list in offers.values) {
        list.sort((a, b) => order.indexOf(a.cycle).compareTo(order.indexOf(b.cycle)));
      }
      return offers;
    } catch (e) {
      appLogger.w('Store subscription products unavailable: $e');
      return null;
    }
  }

  /// Subscribes to [offer] through Google Play; the server sets the plan once Google confirms it.
  Future<StoreOutcome> subscribe(StorePlanOffer offer) async {
    await start();
    final reference = _subscriptionReference;
    if (reference == null) return StoreOutcome.failed;
    final waiting = _waiting[offer.details.id] = Completer<StoreOutcome>();
    final bool started;
    try {
      started = await store.buyNonConsumable(
        purchaseParam: GooglePlayPurchaseParam(productDetails: offer.details, applicationUserName: reference),
      );
    } catch (e) {
      _waiting.remove(offer.details.id);
      appLogger.w('Store subscription sheet did not open: $e');
      return StoreOutcome.failed;
    }
    if (!started) {
      _waiting.remove(offer.details.id);
      return StoreOutcome.failed;
    }
    return waiting.future.timeout(timeout, onTimeout: () {
      _waiting.remove(offer.details.id);
      return StoreOutcome.pending;
    });
  }

  bool _isSubscription(String productId) =>
      _subscriptionProducts.contains(productId) || productId.startsWith('plan_');

  /// Buys [featureKey] (for [jobId]) once, through the store.
  Future<StoreOutcome> buy({required String featureKey, int? jobId}) async {
    await start();
    final Map<String, dynamic> intent;
    try {
      final response = await api.dio.post<dynamic>('/store/intents', data: {
        'platform': platform,
        'feature_key': featureKey,
        if (jobId != null) 'job_id': jobId,
      });
      intent = Map<String, dynamic>.from(response.data as Map);
    } catch (e) {
      appLogger.w('Store purchase could not start: $e');
      return StoreOutcome.failed;
    }
    if (intent['already_owned'] == true) return StoreOutcome.alreadyOwned;

    final productId = intent['product_id']?.toString();
    final reference = intent['reference']?.toString();
    final details = productId == null ? null : await product(productId);
    if (details == null || reference == null) return StoreOutcome.failed;

    final waiting = _waiting[details.id] = Completer<StoreOutcome>();
    final bool started;
    try {
      started = await store.buyConsumable(
        // The reference ties the Google purchase to the purchase the server just started.
        purchaseParam: _param(details, reference),
        // Google: the server consumes it once it has unlocked the feature. Apple has no server-side
        // consume (StoreKit requires autoConsume); the transaction is finished once granted.
        autoConsume: _ios,
      );
    } catch (e) {
      _waiting.remove(details.id);
      appLogger.w('Store payment sheet did not open: $e');
      return StoreOutcome.failed;
    }
    if (!started) {
      _waiting.remove(details.id);
      return StoreOutcome.failed;
    }
    return waiting.future.timeout(timeout, onTimeout: () {
      _waiting.remove(details.id);
      return StoreOutcome.pending;
    });
  }

  void _finish(String productId, StoreOutcome outcome) {
    final waiting = _waiting.remove(productId);
    if (waiting != null && !waiting.isCompleted) waiting.complete(outcome);
  }

  Future<void> _onPurchases(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      switch (purchase.status) {
        case PurchaseStatus.pending:
          _finish(purchase.productID, StoreOutcome.pending);
        case PurchaseStatus.canceled:
          _finish(purchase.productID, StoreOutcome.cancelled);
        case PurchaseStatus.error:
          _finish(purchase.productID, StoreOutcome.failed);
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          await _deliver(purchase);
      }
    }
  }

  /// Sends a paid purchase to the server. Completed only when the server unlocked it.
  Future<void> _deliver(PurchaseDetails purchase) async {
    final subscription = _isSubscription(purchase.productID);
    final Response<dynamic> response;
    try {
      response = await api.dio.post<dynamic>(
        subscription ? '/store/subscriptions' : '/store/purchases',
        data: _ios
            ? {
                // StoreKit 2: the signed transaction (JWS), verified on the server against Apple's root.
                'platform': 'ios',
                'product_id': purchase.productID,
                'signed_transaction': purchase.verificationData.serverVerificationData,
              }
            : {
                'platform': 'android',
                if (!subscription) 'product_id': purchase.productID,
                'purchase_token': purchase.verificationData.serverVerificationData,
              },
        options: Options(validateStatus: (status) => status != null && status < 600),
      );
    } catch (e) {
      // Not confirmed: left open, so Google offers it again at the next launch.
      appLogger.w('Store purchase not confirmed yet: $e');
      _finish(purchase.productID, StoreOutcome.pending);
      return;
    }

    final body = response.data is Map ? response.data as Map : const {};
    if (response.statusCode == 200 && body['granted'] == true) {
      if (purchase.pendingCompletePurchase) {
        try {
          await store.completePurchase(purchase);
        } catch (e) {
          appLogger.w('Store purchase completion failed (the server consumes it): $e');
        }
      }
      _finish(purchase.productID, StoreOutcome.granted);
    } else if (response.statusCode == 202 || (response.statusCode ?? 500) >= 500) {
      _finish(purchase.productID, StoreOutcome.pending);
    } else {
      // Refused (not started from this account, cancelled at Google...): never completed, so
      // Google refunds it.
      appLogger.w('Store purchase refused: ${body['message']}');
      _finish(purchase.productID, StoreOutcome.failed);
    }
  }

  Future<void> dispose() async {
    await _subscription?.cancel();
    _subscription = null;
  }
}
