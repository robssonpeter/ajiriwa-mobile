import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../network/api_client.dart';
import '../utils/app_logger.dart';

/// How the app lets people pay. See `App\Support\MobilePaymentMode` on the server.
enum PaymentMode {
  /// Nothing is sold in the app: no prices, no purchase buttons, no links.
  hidden,

  /// Locked features link out to the website to buy.
  web,

  /// M-Pesa, card and balance payments inside the app.
  inApp,

  /// Google Play / App Store billing. Not built yet, so it behaves as [hidden].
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
PaymentMode effectivePaymentMode(PaymentMode requested, {required bool storeBuild}) {
  if (storeBuild) return PaymentMode.hidden;
  return requested == PaymentMode.store ? PaymentMode.hidden : requested;
}

/// Start-up settings from the server, remembered so the app has an answer before the network does.
class AppConfig extends ChangeNotifier {
  static const _cacheKey = 'app_config_payments';
  static const _defaultWebUrl = 'https://www.ajiriwa.net/subscription/select';

  final ApiClient apiClient;
  final bool storeBuild;

  PaymentMode _requested = PaymentMode.hidden;
  String _webUrl = _defaultWebUrl;

  AppConfig({required this.apiClient, bool? storeBuild}) : storeBuild = storeBuild ?? isStoreBuild;

  /// What the admin asked for.
  PaymentMode get requestedPaymentMode => _requested;

  /// What the app will do.
  PaymentMode get paymentMode => effectivePaymentMode(_requested, storeBuild: storeBuild);

  /// Where the website sells plans.
  String get webUrl => _webUrl;

  void apply(Map<String, dynamic> payments) {
    _requested = PaymentMode.parse(payments['mode']);
    final url = payments['web_url']?.toString();
    if (url != null && url.isNotEmpty) _webUrl = url;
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
        queryParameters: {'platform': platform},
      );
      final payments = (response as Map)['payments'];
      if (payments is! Map) return;

      final map = Map<String, dynamic>.from(payments);
      apply(map);
      await (await SharedPreferences.getInstance()).setString(_cacheKey, jsonEncode(map));
    } catch (e) {
      appLogger.d('App config unavailable, keeping the last known settings: $e');
    }
  }
}
