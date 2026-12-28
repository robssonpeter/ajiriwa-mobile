import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:ajiriwa/core/config/app_config.dart';
import 'package:ajiriwa/core/network/api_client.dart';
import 'package:ajiriwa/features/payments/data/payments_api.dart';
import 'package:ajiriwa/features/payments/presentation/unlock_feature.dart';
import 'package:flutter/material.dart';
import 'package:ajiriwa/features/payments/data/store_billing.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';

import 'helpers/localized_app.dart';

class _Server implements HttpClientAdapter {
  final Map<String, ({int status, Object body})> routes;
  final requests = <RequestOptions>[];
  _Server(this.routes);

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    requests.add(options);
    final r = routes['${options.method} ${options.path}'];
    if (r == null) throw DioException.connectionError(requestOptions: options, reason: 'offline');
    return ResponseBody.fromString(jsonEncode(r.body), r.status, headers: {'content-type': ['application/json']});
  }

  @override
  void close({bool force = false}) {}
}

class _Storage implements FlutterSecureStorage {
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<String?>.value(null);
}

/// Google Play, as far as these tests need it: the purchase it reports is set per test.
class _Play implements BillingPlatform {
  final _stream = StreamController<List<PurchaseDetails>>.broadcast();
  PurchaseStatus answer = PurchaseStatus.purchased;
  PurchaseParam? lastParam;
  bool? lastAutoConsume;
  final completed = <PurchaseDetails>[];
  List<PurchaseDetails> unfinished = [];

  @override
  Stream<List<PurchaseDetails>> get purchaseStream => _stream.stream;
  @override
  Future<bool> isAvailable() async => true;
  @override
  Future<ProductDetailsResponse> queryProductDetails(Set<String> ids) async => ProductDetailsResponse(
        productDetails: [
          for (final id in ids)
            if (id.startsWith('plan_'))
              ..._subscription(id)
            else
              ProductDetails(id: id, title: 'Cover letter', description: '', price: 'TSh 500', rawPrice: 500, currencyCode: 'TZS'),
        ],
        notFoundIDs: const [],
      );
  @override
  Future<bool> buyConsumable({required PurchaseParam purchaseParam, bool autoConsume = true}) async {
    lastParam = purchaseParam;
    lastAutoConsume = autoConsume;
    scheduleMicrotask(() => _stream.add([_purchase(purchaseParam.productDetails.id, answer)]));
    return true;
  }
  @override
  Future<bool> buyNonConsumable({required PurchaseParam purchaseParam}) async {
    lastParam = purchaseParam;
    scheduleMicrotask(() => _stream.add([_purchase(purchaseParam.productDetails.id, answer)]));
    return true;
  }
  @override
  Future<void> completePurchase(PurchaseDetails purchase) async => completed.add(purchase);
  @override
  Future<void> restorePurchases() async {
    if (unfinished.isNotEmpty) scheduleMicrotask(() => _stream.add(unfinished));
  }
}

/// A Play subscription with a weekly and a monthly base plan, plus a promotional offer to ignore.
List<GooglePlayProductDetails> _subscription(String id) {
  SubscriptionOfferDetailsWrapper offer(String basePlan, String price, {String? offerId}) => SubscriptionOfferDetailsWrapper(
        basePlanId: basePlan,
        offerId: offerId,
        offerTags: const [],
        offerIdToken: '$basePlan-token',
        pricingPhases: [
          PricingPhaseWrapper(
            billingCycleCount: 0,
            billingPeriod: basePlan == 'weekly' ? 'P1W' : 'P1M',
            formattedPrice: price,
            priceAmountMicros: 1000000,
            priceCurrencyCode: 'TZS',
            recurrenceMode: RecurrenceMode.infiniteRecurring,
          ),
        ],
      );
  return GooglePlayProductDetails.fromProductDetails(ProductDetailsWrapper(
    description: '',
    name: 'Pro',
    productId: id,
    productType: ProductType.subs,
    title: 'Pro',
    subscriptionOfferDetails: [
      offer('weekly', 'TSh 1,500'),
      offer('monthly', 'TSh 5,000'),
      offer('monthly', 'TSh 2,500', offerId: 'intro'),
    ],
  ));
}

PurchaseDetails _purchase(String productId, PurchaseStatus status) => PurchaseDetails(
      productID: productId,
      verificationData: PurchaseVerificationData(localVerificationData: '', serverVerificationData: 'token-123', source: 'google_play'),
      transactionDate: '0',
      status: status,
    )..pendingCompletePurchase = status == PurchaseStatus.purchased || status == PurchaseStatus.restored;

const _intent = {'already_owned': false, 'product_id': 'cover_letter_one_job', 'reference': 'fp42.abc'};

({StoreBilling billing, _Play play, _Server server}) _setup(Map<String, ({int status, Object body})> routes,
    {String platform = 'android'}) {
  final server = _Server(routes);
  final play = _Play();
  final api = ApiClient(dio: Dio()..httpClientAdapter = server, secureStorage: _Storage());
  return (
    billing: StoreBilling(api: api, store: play, timeout: const Duration(seconds: 2), platform: platform),
    play: play,
    server: server
  );
}

void main() {
  test('paid and confirmed by the server: unlocked, and only then completed', () async {
    final t = _setup({
      'POST /store/intents': (status: 200, body: _intent),
      'POST /store/purchases': (status: 200, body: {'granted': true}),
    });

    final outcome = await t.billing.buy(featureKey: 'cover_letter_assistance', jobId: 7);

    expect(outcome, StoreOutcome.granted);
    expect(t.play.completed, hasLength(1));
    final sent = t.server.requests.last.data as Map;
    expect(sent['purchase_token'], 'token-123');
    expect(sent['product_id'], 'cover_letter_one_job');
  });

  test('the Google purchase carries the server reference and is not consumed by the app', () async {
    final t = _setup({
      'POST /store/intents': (status: 200, body: _intent),
      'POST /store/purchases': (status: 200, body: {'granted': true}),
    });

    await t.billing.buy(featureKey: 'cover_letter_assistance', jobId: 7);

    expect((t.play.lastParam as GooglePlayPurchaseParam).applicationUserName, 'fp42.abc');
    expect(t.play.lastAutoConsume, isFalse);
    expect((t.server.requests.first.data as Map)['job_id'], 7);
  });

  test('App Store: the UUID reference goes to Apple, the signed transaction to the server', () async {
    const uuid = '0000002a-d477-b38f-dabe-0c38477b25d1';
    final t = _setup({
      'POST /store/intents': (status: 200, body: {..._intent, 'reference': uuid}),
      'POST /store/purchases': (status: 200, body: {'granted': true}),
    }, platform: 'ios');

    final outcome = await t.billing.buy(featureKey: 'cover_letter_assistance', jobId: 7);

    expect(outcome, StoreOutcome.granted);
    expect(t.play.lastParam, isNot(isA<GooglePlayPurchaseParam>()));
    expect(t.play.lastParam!.applicationUserName, uuid);
    expect(t.play.lastAutoConsume, isTrue); // StoreKit requires it; finished after the grant
    expect((t.server.requests.first.data as Map)['platform'], 'ios');
    final sent = t.server.requests.last.data as Map;
    expect(sent['platform'], 'ios');
    expect(sent['signed_transaction'], 'token-123');
    expect(sent.containsKey('purchase_token'), isFalse);
    expect(t.play.completed, hasLength(1));
  });

  test('App Store: no subscription plans yet (Google Play only)', () async {
    final t = _setup({}, platform: 'ios');
    expect(await t.billing.planOffers(), isEmpty);
    expect(t.server.requests, isEmpty);
  });

  test('already owned: nothing is bought', () async {
    final t = _setup({'POST /store/intents': (status: 200, body: {'already_owned': true})});

    expect(await t.billing.buy(featureKey: 'cover_letter_assistance', jobId: 7), StoreOutcome.alreadyOwned);
    expect(t.play.lastParam, isNull);
  });

  test('refused by the server: failed, and never completed (Google refunds it)', () async {
    final t = _setup({
      'POST /store/intents': (status: 200, body: _intent),
      'POST /store/purchases': (status: 422, body: {'granted': false, 'message': 'Wrong product'}),
    });

    expect(await t.billing.buy(featureKey: 'cover_letter_assistance', jobId: 7), StoreOutcome.failed);
    expect(t.play.completed, isEmpty);
  });

  test('server unreachable after paying: pending, left open to be delivered again', () async {
    final t = _setup({'POST /store/intents': (status: 200, body: _intent)});

    expect(await t.billing.buy(featureKey: 'cover_letter_assistance', jobId: 7), StoreOutcome.pending);
    expect(t.play.completed, isEmpty);
  });

  test('closing the payment sheet is a cancel, with nothing sent to the server', () async {
    final t = _setup({'POST /store/intents': (status: 200, body: _intent)});
    t.play.answer = PurchaseStatus.canceled;

    expect(await t.billing.buy(featureKey: 'cover_letter_assistance', jobId: 7), StoreOutcome.cancelled);
    expect(t.server.requests.where((r) => r.path == '/store/purchases'), isEmpty);
  });

  test('a purchase left unconfirmed is delivered at the next launch', () async {
    final t = _setup({'POST /store/purchases': (status: 200, body: {'granted': true})});
    t.play.unfinished = [_purchase('cover_letter_one_job', PurchaseStatus.restored)];

    await t.billing.start();
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(t.server.requests.single.path, '/store/purchases');
    expect(t.play.completed, hasLength(1));
  });

  testWidgets('the store offer shows the store price, and the plans (now store subscriptions)', (tester) async {
    final t = _setup({
      'GET /feature-purchase/price': (status: 200, body: {'buyable': true, 'price': 500, 'owned': false}),
      'POST /store/intents': (status: 200, body: _intent),
      'POST /store/purchases': (status: 200, body: {'granted': true}),
    });
    final config = AppConfig(apiClient: t.billing.api, storeBuild: true, storeBillingSupported: true)
      ..apply({'mode': 'store', 'store_products': {'cover_letter_assistance': 'cover_letter_one_job'}});
    bool? unlocked;

    await tester.pumpWidget(localizedApp(Builder(
      builder: (context) => Scaffold(
        body: TextButton(
          onPressed: () async => unlocked = await offerFeatureUnlock(
            context,
            featureKey: 'cover_letter_assistance',
            featureName: 'AI cover letters',
            jobId: 7,
            onSeePlans: () {},
            config: config,
            api: PaymentsApi(apiClient: t.billing.api),
            billing: t.billing,
          ),
          child: const Text('go'),
        ),
      ),
    )));
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();

    expect(find.text('Pay TSh 500 once'), findsOneWidget);
    expect(find.text('See subscription plans'), findsOneWidget);

    await tester.tap(find.text('Pay TSh 500 once'));
    await tester.pumpAndSettle();
    expect(unlocked, isTrue);
  });

  group('plans as subscriptions', () {
    const plans = {
      'reference': 'u7.abc',
      'plans': [
        {'plan_id': 3, 'product_id': 'plan_3', 'base_plans': {'weekly': 'weekly', 'monthly': 'monthly'}},
      ],
    };

    test('each plan comes with its billing periods at the store price, promotions left out', () async {
      final t = _setup({'GET /store/plans': (status: 200, body: plans)});

      final offers = await t.billing.planOffers();

      expect(offers!.keys, [3]);
      expect(offers[3]!.map((o) => '${o.cycle} ${o.priceLabel}'), ['weekly TSh 1,500', 'monthly TSh 5,000']);
    });

    test('subscribing passes the account reference and the server sets the plan', () async {
      final t = _setup({
        'GET /store/plans': (status: 200, body: plans),
        'POST /store/subscriptions': (status: 200, body: {'granted': true, 'plan_id': 3}),
      });
      final offers = await t.billing.planOffers();
      final monthly = offers![3]!.firstWhere((o) => o.cycle == 'monthly');

      final outcome = await t.billing.subscribe(monthly);

      expect(outcome, StoreOutcome.granted);
      final param = t.play.lastParam as GooglePlayPurchaseParam;
      expect(param.applicationUserName, 'u7.abc');
      expect((param.productDetails as GooglePlayProductDetails).offerToken, 'monthly-token');
      final sent = t.server.requests.last;
      expect(sent.path, '/store/subscriptions');
      expect((sent.data as Map)['purchase_token'], 'token-123');
      expect(t.play.completed, hasLength(1));
    });

    test('a subscription renewed or bought elsewhere is sent to the subscription endpoint at launch', () async {
      final t = _setup({'POST /store/subscriptions': (status: 200, body: {'granted': true})});
      t.play.unfinished = [_purchase('plan_3', PurchaseStatus.restored)];

      await t.billing.start();
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(t.server.requests.single.path, '/store/subscriptions');
    });
  });
}
