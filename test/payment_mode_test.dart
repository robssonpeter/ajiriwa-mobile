import 'package:ajiriwa/core/config/app_config.dart';
import 'package:ajiriwa/core/network/api_client.dart';
import 'package:ajiriwa/features/payments/presentation/upgrade_access.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'helpers/localized_app.dart';

class _NoApi implements ApiClient {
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
    Scaffold(body: UpgradeButton(inAppLabel: 'View Plans', onInApp: () {}, config: config)),
  ));
}

void main() {
  group('effective payment mode', () {
    test('unknown or missing values mean hidden', () {
      expect(PaymentMode.parse(null), PaymentMode.hidden);
      expect(PaymentMode.parse('nonsense'), PaymentMode.hidden);
    });

    test('store builds never sell, whatever the server says', () {
      for (final mode in PaymentMode.values) {
        expect(effectivePaymentMode(mode, storeBuild: true), PaymentMode.hidden);
      }
    });

    test('direct builds follow the server, except unbuilt store billing', () {
      expect(effectivePaymentMode(PaymentMode.web, storeBuild: false), PaymentMode.web);
      expect(effectivePaymentMode(PaymentMode.inApp, storeBuild: false), PaymentMode.inApp);
      expect(effectivePaymentMode(PaymentMode.store, storeBuild: false), PaymentMode.hidden);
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
      expect(find.text('View Plans'), findsOneWidget);
    });

    testWidgets('points to the website in web mode', (tester) async {
      await _pump(tester, _config('web', store: false));
      expect(find.text('Upgrade on the website'), findsOneWidget);
      expect(find.text('View Plans'), findsNothing);
    });
  });
}
