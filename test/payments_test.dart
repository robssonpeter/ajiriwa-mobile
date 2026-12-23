import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:ajiriwa/core/di/injection_container.dart';
import 'package:ajiriwa/core/error/exceptions.dart';
import 'package:ajiriwa/core/network/api_client.dart';
import 'package:ajiriwa/features/payments/data/payments_api.dart';
import 'package:ajiriwa/features/payments/presentation/payment_sheet.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'helpers/localized_app.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Answers requests from a table instead of the network.
class _StubAdapter implements HttpClientAdapter {
  final Map<String, ({int status, Object body})> routes;
  final List<RequestOptions> requests = [];

  _StubAdapter(this.routes);

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    requests.add(options);
    final route = routes['${options.method} ${options.path}'] ?? (status: 404, body: <String, dynamic>{});
    return ResponseBody.fromString(
      jsonEncode(route.body),
      route.status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _MemoryStorage implements FlutterSecureStorage {
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<String?>.value(null);
}

({ApiClient client, _StubAdapter adapter}) _client(Map<String, ({int status, Object body})> routes) {
  final adapter = _StubAdapter(routes);
  final dio = Dio()..httpClientAdapter = adapter;
  return (client: ApiClient(dio: dio, secureStorage: _MemoryStorage()), adapter: adapter);
}

void main() {
  group('plan gate responses', () {
    test('403 with can_upgrade becomes a feature-locked error carrying the server message', () async {
      final api = _client({
        'POST /cv-optimizations': (status: 403, body: {'message': 'Used your free optimization.', 'can_upgrade': true}),
      }).client;

      expect(
        () => api.post('/cv-optimizations', data: {}),
        throwsA(isA<FeatureLockedException>().having((e) => e.message, 'message', 'Used your free optimization.')),
      );
    });

    test('403 "Subscription required" is also a feature-locked error', () async {
      final api = _client({
        'POST /cover-letter/generate': (status: 403, body: {'error': 'Subscription required'}),
      }).client;

      expect(() => api.post('/cover-letter/generate', data: {}), throwsA(isA<FeatureLockedException>()));
    });

    test('used-up cover letter rewrites are a locked error that says so', () async {
      final api = _client({
        'POST /cover-letter/generate': (
          status: 403,
          body: {'error': 'subscription_required', 'reason': 'rewrite_limit', 'can_upgrade': true, 'message': 'Buy it again'},
        ),
      }).client;

      expect(
        () => api.post('/cover-letter/generate', data: {}),
        throwsA(isA<FeatureLockedException>()
            .having((e) => e.reason, 'reason', 'rewrite_limit')
            .having((e) => e.message, 'message', 'Buy it again')),
      );
    });

    test('any other 403 stays a plain permission error', () async {
      final api = _client({
        'POST /x': (status: 403, body: {'message': 'Unauthorized access to candidate profile'}),
      }).client;

      expect(
        () => api.post('/x', data: {}),
        throwsA(isA<AuthException>().having((e) => e is FeatureLockedException, 'is locked', false)),
      );
    });

    test('a 402 carries the server message (e.g. not enough balance)', () async {
      final api = _client({
        'POST /feature-purchase/buy-balance': (status: 402, body: {'message': 'Your Ajiriwa balance is not enough for this.'}),
      }).client;

      expect(
        () => api.post('/feature-purchase/buy-balance', data: {}),
        throwsA(isA<ServerException>().having((e) => e.message, 'message', contains('not enough'))),
      );
    });
  });

  group('PaymentsApi', () {
    test('reads a quote', () async {
      final api = PaymentsApi(
        apiClient: _client({
          'GET /feature-purchase/price': (status: 200, body: {'buyable': true, 'price': 500, 'owned': false}),
        }).client,
      );

      final quote = await api.quote('allow_cv_optimizations', jobId: 7);
      expect(quote.buyable, isTrue);
      expect(quote.price, 500);
      expect(quote.owned, isFalse);
    });

    test('an M-Pesa purchase sends the job and phone, and a success means it is paid', () async {
      final stub = _client({
        'POST /feature-purchase/buy-mpesa': (status: 200, body: {'success': true, 'conversation_id': 'c1'}),
      });
      final result = await PaymentsApi(apiClient: stub.client)
          .buyFeature('allow_cv_optimizations', PayMethod.mpesa, jobId: 7, phone: '0712345678');

      expect(result.completed, isTrue);
      final sent = stub.adapter.requests.single.data as Map;
      expect(sent['job_id'], 7);
      expect(sent['phone'], '0712345678');
      expect(sent['feature_key'], 'allow_cv_optimizations');
      expect(sent.containsKey('amount'), isFalse, reason: 'the app must never name its own price');
    });

    test('a card purchase returns the page to open, not a completed payment', () async {
      final result = await PaymentsApi(
        apiClient: _client({
          'POST /feature-purchase/buy': (
            status: 200,
            body: {'redirect_url': 'https://pay.example/checkout', 'order_tracking_id': 'trk-1'},
          ),
        }).client,
      ).buyFeature('allow_cv_optimizations', PayMethod.card, jobId: 7);

      expect(result.completed, isFalse);
      expect(result.redirectUrl, 'https://pay.example/checkout');
      expect(result.trackingId, 'trk-1');
    });

    test('paying from the balance settles at once', () async {
      final result = await PaymentsApi(
        apiClient: _client({
          'POST /feature-purchase/buy-balance': (status: 200, body: {'success': true, 'already_owned': true}),
        }).client,
      ).buyFeature('allow_cv_optimizations', PayMethod.balance, jobId: 7);

      expect(result.completed, isTrue);
    });

    test('a number from the wrong carrier surfaces the server explanation', () async {
      final api = PaymentsApi(
        apiClient: _client({
          'POST /feature-purchase/buy-mpesa': (
            status: 422,
            body: {'success': false, 'message': 'That looks like an Airtel number. M-Pesa can only charge Vodacom numbers.'},
          ),
        }).client,
      );

      expect(
        () => api.buyFeature('allow_cv_optimizations', PayMethod.mpesa, jobId: 7, phone: '0682000000'),
        throwsA(isA<ServerException>().having((e) => e.message, 'message', contains('Vodacom'))),
      );
    });

    test('finds the balance wherever the server nests it', () async {
      final api = PaymentsApi(
        apiClient: _client({
          'GET /v1/balance': (status: 200, body: {'success': true, 'data': {'user_id': 1, 'balance': '1250.00'}}),
        }).client,
      );

      expect(await api.balance(), 1250);
    });
  });

  group('payment sheet', () {
    late PaymentsApi api;

    Future<void> openSheet(
      WidgetTester tester, {
      required StartPayment start,
      required void Function(bool paid) onResult,
    }) async {
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: testLocalizationsDelegates,
        supportedLocales: testSupportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async => onResult(await showPaymentSheet(
                  context,
                  title: 'Unlock CV optimization',
                  amount: 500,
                  start: start,
                )),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      api = PaymentsApi(
        apiClient: _client({
          'GET /v1/balance': (status: 200, body: {'balance': 1000}),
        }).client,
      );
      if (sl.isRegistered<PaymentsApi>()) sl.unregister<PaymentsApi>();
      sl.registerSingleton<PaymentsApi>(api);
    });

    tearDown(() async => sl.reset());

    testWidgets('shows the price and the ways to pay', (tester) async {
      await openSheet(tester, start: (_, __) async => const PaymentStart(), onResult: (_) {});

      expect(find.text('TZS 500'), findsOneWidget);
      expect(find.text('M-Pesa'), findsOneWidget);
      expect(find.text('Card or other mobile money'), findsOneWidget);
      expect(find.text('Ajiriwa balance'), findsOneWidget);
    });

    testWidgets('M-Pesa asks for the phone number, pays, and reports success', (tester) async {
      PayMethod? method;
      String? phone;
      bool? paid;
      await openSheet(
        tester,
        start: (m, p) async {
          method = m;
          phone = p;
          return const PaymentStart(completed: true);
        },
        onResult: (value) => paid = value,
      );

      await tester.tap(find.text('M-Pesa'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '0712 345 678');
      await tester.tap(find.text('Pay TZS 500'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      expect(method, PayMethod.mpesa);
      expect(phone, '0712 345 678');
      expect(paid, isTrue);
    });

    testWidgets('M-Pesa will not start without a phone number', (tester) async {
      var started = false;
      await openSheet(
        tester,
        start: (_, __) async {
          started = true;
          return const PaymentStart(completed: true);
        },
        onResult: (_) {},
      );

      await tester.tap(find.text('M-Pesa'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pay TZS 500'));
      await tester.pumpAndSettle();

      expect(started, isFalse);
      expect(find.textContaining('Enter your M-Pesa phone number'), findsOneWidget);
    });

    testWidgets('a failed payment shows the reason and lets the user try again', (tester) async {
      await openSheet(
        tester,
        start: (_, __) async => throw ServerException('That number is not a Vodacom line.'),
        onResult: (_) {},
      );

      await tester.tap(find.text('M-Pesa'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '0682000000');
      await tester.tap(find.text('Pay TZS 500'));
      await tester.pumpAndSettle();

      expect(find.textContaining('not a Vodacom line'), findsOneWidget);
      expect(find.text('Pay TZS 500'), findsOneWidget);
    });
  });
}
