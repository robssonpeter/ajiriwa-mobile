import 'package:ajiriwa/core/config/app_config.dart';
import 'package:ajiriwa/core/network/api_client.dart';
import 'package:ajiriwa/features/payments/presentation/upgrade_access.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'helpers/localized_app.dart';

class _NoApi implements ApiClient {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

/// Remembers what the app asked the server for.
class _RecordingApi implements ApiClient {
  Map<String, dynamic>? query;

  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? queryParameters, dynamic options}) async {
    query = queryParameters;
    return {'payments': {'mode': 'store'}};
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

AppConfig _config(String mode, {required bool store}) {
  final config = AppConfig(apiClient: _NoApi(), storeBuild: store);
  config.apply({'mode': mode, 'web_url': 'https://example.test/plans'});
  return config;
}

Future<void> _pump(WidgetTester tester, AppConfig config) {
  return tester.pumpWidget(localizedApp(
    Scaffold(body: UpgradeButton(inAppLabel: 'View plans', onInApp: () {}, config: config)),
  ));
}

void main() {
  group('the server is told which build this is', () {
    for (final store in [true, false]) {
      test(store ? 'Google Play build' : 'direct install', () async {
        TestWidgetsFlutterBinding.ensureInitialized();
        SharedPreferences.setMockInitialValues({});
        final api = _RecordingApi();
        await AppConfig(apiClient: api, storeBuild: store).refresh();
        expect(api.query?['distribution'], store ? 'store' : 'direct');
        expect(api.query?['platform'], isNotNull);
      });
    }
  });

  group('effective payment mode', () {
    test('unknown or missing values mean hidden', () {
      expect(PaymentMode.parse(null), PaymentMode.hidden);
      expect(PaymentMode.parse('nonsense'), PaymentMode.hidden);
    });

    test('store builds sell only through the store, whatever the server says', () {
      for (final mode in [PaymentMode.hidden, PaymentMode.web, PaymentMode.inApp]) {
        expect(effectivePaymentMode(mode, storeBuild: true), PaymentMode.hidden, reason: '$mode');
      }
      expect(effectivePaymentMode(PaymentMode.store, storeBuild: true), PaymentMode.store);
    });

    test('store billing needs a store build on a platform where it is built', () {
      expect(effectivePaymentMode(PaymentMode.store, storeBuild: false), PaymentMode.hidden);
      expect(effectivePaymentMode(PaymentMode.store, storeBuild: true, storeBillingSupported: false), PaymentMode.hidden);
    });

    test('direct builds follow the server for the other modes', () {
      expect(effectivePaymentMode(PaymentMode.web, storeBuild: false), PaymentMode.web);
      expect(effectivePaymentMode(PaymentMode.inApp, storeBuild: false), PaymentMode.inApp);
    });

    test('the store product per feature comes from the server', () {
      final config = AppConfig(apiClient: _NoApi(), storeBuild: true, storeBillingSupported: true)
        ..apply({'mode': 'store', 'store_products': {'cover_letter_assistance': 'cover_letter_one_job'}});
      expect(config.paymentMode, PaymentMode.store);
      expect(config.storeProductFor('cover_letter_assistance'), 'cover_letter_one_job');
      expect(config.storeProductFor('allow_cv_optimizations'), isNull);
    });

    test('config parses the server answer', () {
      final config = _config('in_app', store: false);
      expect(config.paymentMode, PaymentMode.inApp);
      expect(config.webUrl, 'https://example.test/plans');
      expect(_config('in_app', store: true).paymentMode, PaymentMode.hidden);
    });
  });

  group('UpgradeButton', () {
    testWidgets('is absent when payments are hidden or the build is a store build', (tester) async {
      await _pump(tester, _config('hidden', store: false));
      expect(find.byType(OutlinedButton), findsNothing);

      await _pump(tester, _config('in_app', store: true));
      expect(find.byType(OutlinedButton), findsNothing);
    });

    testWidgets('shows the in-app label in in-app mode', (tester) async {
      await _pump(tester, _config('in_app', store: false));
      expect(find.text('View plans'), findsOneWidget);
    });

    testWidgets('points to the website in web mode', (tester) async {
      await _pump(tester, _config('web', store: false));
      expect(find.text('Upgrade on the website'), findsOneWidget);
      expect(find.text('View plans'), findsNothing);
    });
  });
}
