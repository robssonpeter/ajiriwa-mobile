import 'dart:async';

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
  Future<void> completePurchase(PurchaseDetails purchase) => _iap.completePurchase(purchase);
  @override
  Future<void> restorePurchases() => _iap.restorePurchases();
}

/// One-off purchases through Google Play Billing, confirmed by the server.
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

  StoreBilling({required this.api, BillingPlatform? store, this.timeout = const Duration(minutes: 10)})
      : store = store ?? PluginBillingPlatform();

  StreamSubscription<List<PurchaseDetails>>? _subscription;
  final Map<String, Completer<StoreOutcome>> _waiting = {};
  final Map<String, ProductDetails> _products = {};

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

  /// Buys [featureKey] (for [jobId]) once, through the store.
  Future<StoreOutcome> buy({required String featureKey, int? jobId}) async {
    await start();
    final Map<String, dynamic> intent;
    try {
      final response = await api.dio.post<dynamic>('/store/intents', data: {
        'platform': 'android',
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
        purchaseParam: GooglePlayPurchaseParam(productDetails: details, applicationUserName: reference),
        // The server consumes it once it has unlocked the feature.
        autoConsume: false,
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
    final Response<dynamic> response;
    try {
      response = await api.dio.post<dynamic>(
        '/store/purchases',
        data: {
          'platform': 'android',
          'product_id': purchase.productID,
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
