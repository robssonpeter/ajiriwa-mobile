import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../network/api_client.dart';
import '../update/app_update.dart';
import '../utils/app_logger.dart';

/// How the app lets people pay. See `App\Support\MobilePaymentMode` on the server.
enum PaymentMode {
  /// Nothing is sold in the app: no prices, no purchase buttons, no links.
  hidden,

  /// Locked features link out to the website to buy.
  web,

  /// M-Pesa, card and balance payments inside the app.
  inApp,

  /// Google Play billing (one-off purchases). Store builds on Android only; elsewhere it behaves
  /// as [hidden] (App Store billing is not built yet).
  store;

  static PaymentMode parse(Object? value) => switch (value) {
        'web' => PaymentMode.web,
        'in_app' => PaymentMode.inApp,
        'store' => PaymentMode.store,
        _ => PaymentMode.hidden,
      };
}

/// Set with `--dart-define=DISTRIBUTION=store|direct`. Release builds are treated as store builds
/// unless told otherwise, so forgetting the flag can only ever be the safe mistake.
const String _distribution = String.fromEnvironment(
  'DISTRIBUTION',
  defaultValue: kReleaseMode ? 'store' : 'direct',
);

/// Whether this build came from (or is destined for) Google Play or the App Store.
bool get isStoreBuild => _distribution != 'direct';

/// The mode actually used, given what the admin asked for and how the app was distributed.
///
/// Stores do not allow selling digital features through outside payment methods or linking out
/// to buy them, so a store build never enables `web` or `inApp`, whatever the server says. A mode
/// switched on after review would be worse than none.
///
/// The store's own billing is the one way a store build may sell, and it needs the store: a
/// direct install never uses it. [storeBillingSupported]: Google Play on Android, the App Store on iOS.
PaymentMode effectivePaymentMode(
  PaymentMode requested, {
  required bool storeBuild,
  bool storeBillingSupported = true,
}) {
  if (requested == PaymentMode.store) {
    return storeBuild && storeBillingSupported ? PaymentMode.store : PaymentMode.hidden;
  }
  return storeBuild ? PaymentMode.hidden : requested;
}

/// Start-up settings from the server, remembered so the app has an answer before the network does.
class AppConfig extends ChangeNotifier {
  static const _cacheKey = 'app_config_payments';
  static const _defaultWebUrl = 'https://www.ajiriwa.net/subscription/select';

  final ApiClient apiClient;
  final bool storeBuild;

  /// Whether this platform has store billing built (Google Play only for now).
  final bool storeBillingSupported;

  PaymentMode _requested = PaymentMode.hidden;
  String _webUrl = _defaultWebUrl;
  Map<String, String> _storeProducts = const {};
  AppUpdateConfig _update = AppUpdateConfig.none;
  final _refreshed = Completer<void>();

  AppConfig({required this.apiClient, bool? storeBuild, bool? storeBillingSupported})
      : storeBuild = storeBuild ?? isStoreBuild,
        storeBillingSupported = storeBillingSupported ?? (!kIsWeb && (Platform.isAndroid || Platform.isIOS));

  /// What the admin asked for.
  PaymentMode get requestedPaymentMode => _requested;

  /// What the app will do.
  PaymentMode get paymentMode =>
      effectivePaymentMode(_requested, storeBuild: storeBuild, storeBillingSupported: storeBillingSupported);

  /// The store product sold for a feature (`cover_letter_assistance` -> `cover_letter_one_job`), or
  /// null when the store does not sell it.
  String? storeProductFor(String featureKey) => _storeProducts[featureKey];

  /// Where the website sells plans.
  String get webUrl => _webUrl;

  /// Newest and minimum versions for this install, from the last server answer this launch.
  AppUpdateConfig get update => _update;

  /// Completes once the first refresh of this launch has finished, answered or not.
  Future<void> get refreshed => _refreshed.future;

  void apply(Map<String, dynamic> payments) {
    _requested = PaymentMode.parse(payments['mode']);
    final url = payments['web_url']?.toString();
    if (url != null && url.isNotEmpty) _webUrl = url;
    final products = payments['store_products'];
    _storeProducts = products is Map
        ? {for (final e in products.entries) if (e.value != null) e.key.toString(): e.value.toString()}
        : const {};
    notifyListeners();
  }

  /// Use the last answer from the server straight away, then ask for a fresh one.
  Future<void> load() async {
    await _loadCached();
    unawaited(refresh());
  }

  Future<void> _loadCached() async {
    try {
      final raw = (await SharedPreferences.getInstance()).getString(_cacheKey);
      if (raw != null) apply(Map<String, dynamic>.from(jsonDecode(raw) as Map));
    } catch (_) {
      // No cache: stay on the safe default until the server answers.
    }
  }

  Future<void> refresh() async {
    try {
      final platform = (!kIsWeb && Platform.isIOS) ? 'ios' : 'android';
      final response = await apiClient.get(
        '/app-config',
        // The server keeps a separate payment setting for the Google Play build (Play billing) and
        // for direct installs (M-Pesa and card in the app)
        queryParameters: {'platform': platform, 'distribution': storeBuild ? 'store' : 'direct'},
      );
      // Not cached: an update prompt must follow the server of this launch, not of the last one.
      _update = AppUpdateConfig.fromJson((response as Map)['update']);
      final payments = response['payments'];
      if (payments is! Map) return;

      final map = Map<String, dynamic>.from(payments);
      apply(map);
      await (await SharedPreferences.getInstance()).setString(_cacheKey, jsonEncode(map));
    } catch (e) {
      appLogger.d('App config unavailable, keeping the last known settings: $e');
    } finally {
      if (!_refreshed.isCompleted) _refreshed.complete();
    }
  }
}
