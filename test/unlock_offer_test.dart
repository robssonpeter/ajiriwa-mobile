import 'package:ajiriwa/core/config/app_config.dart';
import 'package:ajiriwa/core/network/api_client.dart';
import 'package:ajiriwa/features/payments/data/payments_api.dart';
import 'package:ajiriwa/features/payments/presentation/unlock_feature.dart';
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

Future<void> _open(WidgetTester tester, AppConfig config, {String? hint, String? label}) async {
  await tester.pumpWidget(localizedApp(Builder(
    builder: (context) => Scaffold(
      body: ElevatedButton(
        onPressed: () => offerFeatureUnlock(
          context,
          featureKey: 'cover_letter_assistance',
          featureName: 'AI cover letters',
          onSeePlans: () {},
          config: config,
          fallbackHint: hint,
          fallbackLabel: label,
        ),
        child: const Text('go'),
      ),
    ),
  )));
  await tester.tap(find.text('go'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('where nothing is sold, the sheet says what the person can still do instead of ending at OK', (tester) async {
    await _open(tester, _config('in_app', store: true),
        hint: 'You can still write your own cover letter in the box below.', label: 'Write my own');

    expect(find.text("AI cover letters isn't switched on for your account."), findsOneWidget);
    expect(find.text('You can still write your own cover letter in the box below.'), findsOneWidget);
    expect(find.text('Write my own'), findsOneWidget);
    expect(find.text('OK'), findsNothing);
    // no price, no purchase, no link out
    expect(find.textContaining('Upgrade'), findsNothing);
    expect(find.textContaining('Pay'), findsNothing);
  });

  testWidgets('without a hint it is still the plain notice with OK, as before', (tester) async {
    await _open(tester, _config('hidden', store: false));

    expect(find.text('OK'), findsOneWidget);
  });

  testWidgets('the website-upgrade mode keeps its button and shows the hint too', (tester) async {
    await _open(tester, _config('web', store: false), hint: 'Hint here');

    expect(find.text('Upgrade on the website'), findsOneWidget);
    expect(find.text('Hint here'), findsOneWidget);
  });

  testWidgets('the tapped button closes the sheet', (tester) async {
    await _open(tester, _config('hidden', store: true), hint: 'h', label: 'Write my own');

    await tester.tap(find.text('Write my own'));
    await tester.pumpAndSettle();

    expect(find.text('Write my own'), findsNothing);
  });

  group('the offer when payments are on', () {
    testWidgets('its title is in the app language, not half English', (tester) async {
      await tester.pumpWidget(localizedApp(
        Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () => offerFeatureUnlock(
                context,
                featureKey: 'cover_letter_assistance',
                featureName: 'Barua za maombi za AI',
                onSeePlans: () {},
                config: _config('in_app', store: false),
                api: _Quote(),
              ),
              child: const Text('go'),
            ),
          ),
        ),
        locale: const Locale('sw'),
      ));
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();

      expect(find.text('Unahitaji mpango wa juu zaidi kutumia Barua za maombi za AI'), findsOneWidget);
      expect(find.textContaining('needs an upgrade'), findsNothing);
    });
  });
}

class _Quote implements PaymentsApi {
  @override
  Future<UnlockQuote> quote(String featureKey, {int? jobId}) async => const UnlockQuote(buyable: true, owned: false, price: 500);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
