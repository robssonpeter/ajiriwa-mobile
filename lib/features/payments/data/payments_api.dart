import '../../../core/error/exceptions.dart';
import '../../../core/network/api_client.dart';

/// How the user pays.
enum PayMethod {
  /// M-Pesa PIN prompt on the user's phone (Vodacom).
  mpesa,

  /// Card or another mobile-money service, through Pesapal's hosted page.
  card,

  /// The user's Ajiriwa balance.
  balance,
}

/// What a one-off purchase of a feature costs and whether the user already has it.
class UnlockQuote {
  final bool buyable;
  final double? price;
  final bool owned;

  const UnlockQuote({required this.buyable, this.price, required this.owned});
}

/// The result of asking the server to start a payment.
class PaymentStart {
  /// The payment is already complete (balance payment, M-Pesa confirmed, or already owned).
  final bool completed;

  /// Where to send the user to pay on a hosted page (card / other mobile money).
  final String? redirectUrl;
  final String? trackingId;

  /// M-Pesa reference used to ask whether the prompt was approved.
  final String? conversationId;
  final String? message;

  const PaymentStart({
    this.completed = false,
    this.redirectUrl,
    this.trackingId,
    this.conversationId,
    this.message,
  });
}

/// Talks to the payment endpoints. Prices are decided by the server; the app never sends one.
class PaymentsApi {
  /// M-Pesa answers only after the customer responds to the prompt, which can take a while.
  static const _mpesaWait = Duration(seconds: 90);

  final ApiClient apiClient;

  PaymentsApi({required this.apiClient});

  Future<UnlockQuote> quote(String featureKey, {int? jobId}) async {
    final response = await apiClient.get('/feature-purchase/price', queryParameters: {
      'feature_key': featureKey,
      if (jobId != null) 'job_id': jobId,
    });
    final json = response as Map<String, dynamic>;
    return UnlockQuote(
      buyable: json['buyable'] == true,
      price: (json['price'] as num?)?.toDouble(),
      owned: json['owned'] == true,
    );
  }

  /// The user's Ajiriwa balance in TZS, or null if it could not be read.
  Future<double?> balance() async {
    try {
      // /api/v1/balance: the client's base URL already ends in /api/v1 ('/v1/balance' went to
      // /api/v1/v1/balance, a 404, so the balance option never showed).
      final response = await apiClient.get('/balance');
      return _findNumber(response, const ['balance', 'ajiriwa_balance', 'amount']);
    } catch (_) {
      return null;
    }
  }

  /// Start a one-off purchase of [featureKey] (for [jobId] where the feature is per job).
  Future<PaymentStart> buyFeature(
    String featureKey,
    PayMethod method, {
    int? jobId,
    String? phone,
  }) async {
    final path = switch (method) {
      PayMethod.mpesa => '/feature-purchase/buy-mpesa',
      PayMethod.card => '/feature-purchase/buy',
      PayMethod.balance => '/feature-purchase/buy-balance',
    };
    final response = await apiClient.post(
      path,
      data: {
        'feature_key': featureKey,
        if (jobId != null) 'job_id': jobId,
        if (phone != null && phone.isNotEmpty) 'phone': phone,
        'from_url': 'https://www.ajiriwa.net/browse/jobs',
      },
      receiveTimeout: method == PayMethod.mpesa ? _mpesaWait : null,
    );
    return _parse(response, method);
  }

  /// Start paying for a subscription plan.
  Future<PaymentStart> payPlan(
    int planId,
    PayMethod method, {
    String? phone,
    String billingCycle = 'monthly',
  }) async {
    if (method == PayMethod.balance) {
      // The website's charge: the price comes from the plan, the balance is checked and deducted in
      // one go, and the plan is on when it answers (402 with a message when the balance is short).
      final response = await apiClient.post('/subscription/charge', data: {
        'plan_id': planId,
        'billing_cycle': billingCycle,
      });
      return _parse(response, method);
    }
    final isMpesa = method == PayMethod.mpesa;
    final response = await apiClient.post(
      isMpesa ? '/subscription/init-mpesa' : '/subscription/initiate',
      data: {
        'plan_id': planId,
        if (isMpesa) 'billing_cycle': billingCycle,
        if (isMpesa && phone != null) 'phone': phone,
        'from_url': 'https://www.ajiriwa.net/subscription/select',
      },
      receiveTimeout: isMpesa ? _mpesaWait : null,
    );
    return _parse(response, method);
  }

  /// `Completed`, `Failed`, `Pending`... for an M-Pesa payment.
  Future<String> mpesaStatus(String conversationId) async {
    final response = await apiClient.get(
      '/subscription/check-mpesa-status',
      queryParameters: {'conversation_id': conversationId},
    );
    return (response as Map<String, dynamic>)['payment_status_description']?.toString() ?? 'Pending';
  }

  /// `Completed`, `Failed`, `Pending`... for a hosted-page (Pesapal) payment.
  Future<String> cardStatus(String trackingId) async {
    final response = await apiClient.get('/payment/status', queryParameters: {'tracking_id': trackingId});
    return (response as Map<String, dynamic>)['payment_status_description']?.toString() ?? 'Pending';
  }

  PaymentStart _parse(dynamic response, PayMethod method) {
    final json = (response is Map) ? Map<String, dynamic>.from(response) : <String, dynamic>{};
    final message = json['message']?.toString();

    if (json['success'] == false) {
      throw ServerException(message ?? 'The payment could not be started.');
    }

    final url = (json['redirect_url'] ?? json['payment_url'] ?? json['url'])?.toString();
    final tracking = (json['order_tracking_id'] ?? json['tracking_id'])?.toString();

    return PaymentStart(
      // Balance payments and already-owned unlocks settle at once; an M-Pesa call that returns
      // success has already been confirmed by the customer on their phone.
      completed: json['already_owned'] == true ||
          ((method == PayMethod.mpesa || method == PayMethod.balance) && json['success'] == true),
      redirectUrl: (url != null && url.isNotEmpty) ? url : null,
      trackingId: (tracking != null && tracking.isNotEmpty) ? tracking : null,
      conversationId: json['conversation_id']?.toString(),
      message: message,
    );
  }

  double? _findNumber(dynamic node, List<String> keys) {
    if (node is Map) {
      for (final key in keys) {
        final value = node[key];
        if (value is num) return value.toDouble();
        if (value is String) {
          final parsed = double.tryParse(value);
          if (parsed != null) return parsed;
        }
      }
      for (final value in node.values) {
        final found = _findNumber(value, keys);
        if (found != null) return found;
      }
    }
    return null;
  }
}
