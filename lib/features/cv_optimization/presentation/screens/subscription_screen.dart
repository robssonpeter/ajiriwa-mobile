import '../../../../core/l10n/locale_controller.dart';
import 'package:flutter/material.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/utils/money.dart';
import '../../../payments/data/payments_api.dart';
import '../../../payments/data/store_billing.dart';
import '../../../../core/config/app_config.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../payments/presentation/payment_sheet.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/subscription_plan.dart';
import '../bloc/cv_optimization_bloc.dart';
import '../bloc/cv_optimization_event.dart';
import '../bloc/cv_optimization_state.dart';
import '../../../../core/widgets/app_loader.dart';

class SubscriptionScreen extends StatefulWidget {
  /// What the plans are for: 'cv_assistant' lists every plan that unlocks a CV the assistant wrote
  /// (including the cheapest), null the default list (CV-job optimization).
  final String? feature;

  const SubscriptionScreen({super.key, this.feature});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  /// Store builds sell plans as Google Play subscriptions, at Google's prices.
  bool get _store => sl<AppConfig>().paymentMode == PaymentMode.store;

  /// The plans sold in the store and their billing periods; null while loading or unavailable.
  Map<int, List<StorePlanOffer>>? _storeOffers;
  bool _storeLoading = false;

  @override
  void initState() {
    super.initState();
    context.read<CvOptimizationBloc>().add(LoadSubscriptionPlans(feature: widget.feature));
    if (_store) _loadStoreOffers();
  }

  Future<void> _loadStoreOffers() async {
    setState(() => _storeLoading = true);
    final offers = await sl<StoreBilling>().planOffers();
    if (!mounted) return;
    setState(() {
      _storeOffers = offers ?? const {};
      _storeLoading = false;
    });
  }

  String _cycleLabel(String cycle) => switch (cycle) {
        'weekly' => context.l10n.storeCycleWeekly,
        'annual' => context.l10n.storeCycleYearly,
        _ => context.l10n.storeCycleMonthly,
      };

  /// Google Play: choose the billing period (when there is more than one) and subscribe.
  Future<void> _subscribeInStore(SubscriptionPlan plan) async {
    final offers = _storeOffers?[plan.id] ?? const <StorePlanOffer>[];
    if (offers.isEmpty) return;
    final offer = offers.length == 1
        ? offers.first
        : await showModalBottomSheet<StorePlanOffer>(
            context: context,
            builder: (sheet) => SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(context.l10n.chooseBillingPeriod,
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                  ),
                  for (final o in offers)
                    ListTile(
                      title: Text(_cycleLabel(o.cycle)),
                      trailing: Text(o.priceLabel, style: const TextStyle(fontWeight: FontWeight.w700)),
                      onTap: () => Navigator.pop(sheet, o),
                    ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          );
    if (offer == null || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final l10n = context.l10n;
    messenger.showSnackBar(SnackBar(content: Text(l10n.paymentStarting)));
    final outcome = await sl<StoreBilling>().subscribe(offer);
    messenger.hideCurrentSnackBar();
    switch (outcome) {
      case StoreOutcome.granted:
      case StoreOutcome.alreadyOwned:
        messenger.showSnackBar(SnackBar(content: Text(l10n.planActive(plan.name)), backgroundColor: Colors.green));
        navigator.pop();
      case StoreOutcome.pending:
        messenger.showSnackBar(SnackBar(content: Text(l10n.paymentPending)));
      case StoreOutcome.cancelled:
        break;
      case StoreOutcome.failed:
        messenger.showSnackBar(SnackBar(content: Text(l10n.paymentFailedTryAgain), backgroundColor: Colors.red));
    }
  }

  Widget _manageInStore() => TextButton.icon(
        onPressed: () => launchUrl(
          Uri.parse('https://play.google.com/store/account/subscriptions?package=net.ajiriwa.app'),
          mode: LaunchMode.externalApplication,
        ),
        icon: const Icon(Icons.open_in_new, size: 18),
        label: Text(context.l10n.manageStoreSubscription),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        foregroundColor: Theme.of(context).colorScheme.onSurface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, size: 24),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(context.l10n.subscriptionPlans,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.onSurface)),
      ),
      body: BlocConsumer<CvOptimizationBloc, CvOptimizationState>(
        listener: (context, state) {
          if (state is PaymentInitiated) {
            if (state.paymentUrl.isNotEmpty) {
              Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => BlocProvider.value(
                  value: context.read<CvOptimizationBloc>(),
                  child: PaymentWebViewScreen(
                    paymentUrl: state.paymentUrl,
                    trackingId: state.trackingId,
                  ),
                ),
              ));
            }
          } else if (state is PaymentError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: Colors.red),
            );
          }
        },
        builder: (context, state) => ContentReveal(
          ready: !(state is SubscriptionPlansLoading || state is PaymentInitiating),
          child: Builder(builder: (context) {
          if (state is SubscriptionPlansLoading || state is PaymentInitiating) {
            return _buildSkeleton();
          }
          if (state is SubscriptionPlansLoaded) {
            return _buildPlansList(context, state.plans);
          }
          if (state is PaymentError) {
            return _buildError(context, state.message);
          }
          return _buildSkeleton();
        })),
      ),
    );
  }

  /// Choose how to pay (M-Pesa, card or other mobile money) and pay for the plan.
  Future<void> _pay(SubscriptionPlan plan) async {
    if (_store) return _subscribeInStore(plan);
    final api = sl<PaymentsApi>();
    final paid = await showPaymentSheet(
      context,
      title: context.l10n.subscribeTo(plan.name),
      subtitle: context.l10n.billedMonthly,
      amount: plan.effectivePrice,
      // Plans can be paid from the Ajiriwa balance too (this sheet is the direct build's; the Play
      // build sells plans through Google Play instead).
      start: (method, phone) => api.payPlan(plan.id, method, phone: phone),
    );
    if (!paid || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.planActive(plan.name))),
    );
    Navigator.of(context).pop();
  }

  Widget _buildPlansList(BuildContext context, List<SubscriptionPlan> plans) {
    if (_store && (_storeLoading || _storeOffers == null)) return _buildSkeleton();
    final candidatePlans = plans
        .where((p) => p.userType == null || p.userType == 'candidate' || p.userType == 'both')
        // In the store, only the plans Google Play sells (with their prices)
        .where((p) => !_store || (_storeOffers?[p.id]?.isNotEmpty ?? false))
        .toList();

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _buildHeader()),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => _buildPlanCard(context, candidatePlans[index], index, candidatePlans.length),
              childCount: candidatePlans.length,
            ),
          ),
        ),
        if (_store)
          SliverToBoxAdapter(
            child: Padding(padding: const EdgeInsets.only(bottom: 24), child: Center(child: _manageInStore())),
          ),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1F2937), Color(0xFF111827)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.workspace_premium_rounded, color: AppTheme.primaryColor, size: 32),
          ),
          const SizedBox(height: 14),
          Text(context.l10n.unlockPremium,
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(
            context.l10n.premiumHint,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white60, fontSize: 13, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanCard(BuildContext context, SubscriptionPlan plan, int index, int count) {
    // "Most popular" marks the middle of a real tier list; a list filtered to one feature (Auto-Apply)
    // put it on whatever came second, a person's own custom plan.
    final isPopular = count >= 3 && index == 1;
    final price = plan.effectivePrice;
    final hasOffer = plan.offerPrice != null && plan.offerPrice! < plan.price;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: isPopular
            ? Border.all(color: AppTheme.primaryColor, width: 2)
            : Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: isPopular
                ? AppTheme.primaryColor.withOpacity(0.1)
                : Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          if (isPopular)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: const BoxDecoration(
                color: AppTheme.primaryDeep,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(14),
                  topRight: Radius.circular(14),
                ),
              ),
              child: const Text('MOST POPULAR',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1)),
            ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(plan.name,
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.onSurface)),
                          if (plan.offerName != null)
                            Container(
                              margin: const EdgeInsets.only(top: 4),
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.orange.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(plan.offerName!,
                                  style: const TextStyle(color: Colors.orange, fontSize: 12, fontWeight: FontWeight.w600)),
                            ),
                        ],
                      ),
                    ),
                    if (_store)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          for (final o in _storeOffers?[plan.id] ?? const <StorePlanOffer>[])
                            Text('${_cycleLabel(o.cycle)} · ${o.priceLabel}',
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.primaryColor)),
                        ],
                      )
                    else
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (hasOffer)
                          Text(formatTzs(plan.price),
                              style: TextStyle(
                                  fontSize: 13,
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                  decoration: TextDecoration.lineThrough)),
                        Text(formatTzs(price),
                            style: const TextStyle(
                                fontSize: 22, fontWeight: FontWeight.w800, color: AppTheme.primaryColor)),
                        Text('/month', style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                      ],
                    ),
                  ],
                ),
                if (!_store && plan.yearlyPrice != null && plan.yearlyPrice! > 0) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.savings_rounded, size: 14, color: AppTheme.primaryColor),
                        const SizedBox(width: 6),
                        Text('${formatTzs(plan.yearlyPrice!)}/year — Save more!',
                            style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.secondary, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ],
                if (plan.features.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Divider(color: Theme.of(context).colorScheme.outlineVariant),
                  const SizedBox(height: 12),
                  ...plan.features.take(6).map((f) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            const Icon(Icons.check_circle_rounded, size: 16, color: AppTheme.primaryColor),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(f,
                                  style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurface)),
                            ),
                          ],
                        ),
                      )),
                ],
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  // The popular plan gets the solid button; the others an outlined one in the brand colour
                  // (it was a navy button that matched nothing else in the app).
                  child: isPopular
                      ? ElevatedButton(
                          onPressed: () => _pay(plan),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryDeep,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                          ),
                          child: Text(context.l10n.subscribeTo(plan.name)),
                        )
                      : OutlinedButton(
                          onPressed: () => _pay(plan),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Theme.of(context).colorScheme.primary,
                            side: BorderSide(color: Theme.of(context).colorScheme.primary),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                          ),
                          child: Text(context.l10n.subscribeTo(plan.name)),
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline_rounded, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.read<CvOptimizationBloc>().add(LoadSubscriptionPlans(feature: widget.feature)),
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryDeep, foregroundColor: Colors.white),
              child: Text(context.l10n.retry),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkeleton() {
    return Skeleton(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(height: 180, decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(16))),
            const SizedBox(height: 16),
            ...List.generate(3, (_) => Container(
              margin: const EdgeInsets.only(bottom: 16),
              height: 260,
              decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(16)),
            )),
          ],
        ),
      ),
    );
  }
}

// Payment WebView Screen
class PaymentWebViewScreen extends StatefulWidget {
  final String paymentUrl;
  final String trackingId;

  const PaymentWebViewScreen({
    super.key,
    required this.paymentUrl,
    required this.trackingId,
  });

  @override
  State<PaymentWebViewScreen> createState() => _PaymentWebViewScreenState();
}

class _PaymentWebViewScreenState extends State<PaymentWebViewScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        onPageStarted: (_) => setState(() => _isLoading = true),
        onPageFinished: (url) {
          setState(() => _isLoading = false);
          // Detect return from payment gateway
          if (url.contains('payment_status') || url.contains('OrderTrackingId')) {
            _handlePaymentReturn(url);
          }
        },
        onNavigationRequest: (request) {
          // Allow all navigation within the payment flow
          return NavigationDecision.navigate;
        },
      ))
      ..loadRequest(Uri.parse(widget.paymentUrl));
  }

  void _handlePaymentReturn(String url) {
    final uri = Uri.parse(url);
    final trackingId = uri.queryParameters['OrderTrackingId'] ??
        uri.queryParameters['tracking_id'] ??
        widget.trackingId;
    final status = uri.queryParameters['payment_status'] ?? '';

    if (status.toLowerCase() == 'completed' || status.toLowerCase() == 'success') {
      _showPaymentResult(true, context.l10n.paymentSuccessful, context.l10n.subscriptionActivated);
    } else if (status.isNotEmpty) {
      context.read<CvOptimizationBloc>().add(CheckPaymentStatus(trackingId));
    }
  }

  void _showPaymentResult(bool success, String title, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              success ? Icons.check_circle_rounded : Icons.error_outline_rounded,
              size: 56,
              color: success ? AppTheme.primaryColor : Colors.red,
            ),
            const SizedBox(height: 16),
            Text(title,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(message,
                style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant),
                textAlign: TextAlign.center),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                Navigator.of(context).pop();
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryDeep,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: Text(context.l10n.done),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CvOptimizationBloc, CvOptimizationState>(
      listener: (context, state) {
        if (state is PaymentStatusChecked) {
          _showPaymentResult(
            state.isCompleted,
            state.isCompleted ? context.l10n.paymentSuccessful : context.l10n.paymentPending,
            state.isCompleted
                ? context.l10n.subscriptionActivated
                : context.l10n.paymentStatusLater(state.status),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Theme.of(context).colorScheme.surface,
          foregroundColor: Theme.of(context).colorScheme.onSurface,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            onPressed: () => _confirmExit(context),
          ),
          title: Text(context.l10n.securePayment,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurface)),
          actions: [
            if (!_isLoading)
              IconButton(
                icon: Icon(Icons.refresh_rounded, color: Theme.of(context).colorScheme.onSurfaceVariant),
                onPressed: () => _controller.reload(),
              ),
          ],
        ),
        body: Stack(
          children: [
            WebViewWidget(controller: _controller),
            if (_isLoading)
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AppLoader(),
                    SizedBox(height: 16),
                    Text(context.l10n.loadingSecurePayment, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _confirmExit(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(context.l10n.exitPayment),
        content: Text(context.l10n.exitPaymentMessage),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(context.l10n.stay)),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.of(context).pop();
            },
            child: Text(context.l10n.exit, style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
