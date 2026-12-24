import 'package:ajiriwa/core/config/app_config.dart';
import 'package:ajiriwa/core/network/api_client.dart';
import 'package:ajiriwa/features/cv_assistant/presentation/cv_locked_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/localized_app.dart';

class _NoNetwork implements ApiClient {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

AppConfig _payments(String mode, {bool store = false}) =>
    AppConfig(apiClient: _NoNetwork(), storeBuild: store)..apply({'mode': mode, 'web_url': 'https://example.test/plans'});

Future<void> _open(WidgetTester tester, AppConfig config) async {
  await tester.pumpWidget(localizedApp(Builder(
    builder: (context) => TextButton(
      onPressed: () => showCvLockedDialog(context, config: config),
      child: const Text('download'),
    ),
  )));
  await tester.tap(find.text('download'));
  await tester.pumpAndSettle();
}

void main() {
  test('where a locked CV can be unlocked follows the payment mode', () {
    expect(cvUnlockRoute(_payments('in_app')), CvUnlockRoute.plans);
    expect(cvUnlockRoute(_payments('web')), CvUnlockRoute.website);
    expect(cvUnlockRoute(_payments('hidden')), CvUnlockRoute.none);
    expect(cvUnlockRoute(_payments('in_app', store: true)), CvUnlockRoute.none);
    // Store mode: plans are Google Play subscriptions
    expect(
      cvUnlockRoute(AppConfig(apiClient: _NoNetwork(), storeBuild: true, storeBillingSupported: true)..apply({'mode': 'store'})),
      CvUnlockRoute.plans,
    );
  });

  testWidgets('the direct build offers the plans', (tester) async {
    await _open(tester, _payments('in_app'));

    expect(find.text('Your CV is locked'), findsOneWidget);
    expect(find.text('Choose a plan'), findsOneWidget);
    expect(find.text('Not now'), findsOneWidget);
  });

  testWidgets('website mode sends to the website', (tester) async {
    await _open(tester, _payments('web'));

    expect(find.text('Upgrade on the website'), findsOneWidget);
    expect(find.text('Choose a plan'), findsNothing);
  });

  testWidgets('a store build only says so: no plan, no price, no link', (tester) async {
    await _open(tester, _payments('in_app', store: true));

    expect(find.text('Your CV is locked'), findsOneWidget);
    expect(find.text("This isn't switched on for your account."), findsOneWidget);
    expect(find.text('OK'), findsOneWidget);
    expect(find.text('Choose a plan'), findsNothing);
    expect(find.textContaining('website'), findsNothing);
    expect(find.textContaining('plan'), findsNothing);
  });
}
