import '../../../core/l10n/locale_controller.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/config/app_config.dart';
import '../../../core/di/injection_container.dart';

/// Opens the website page where plans are sold, in the browser.
Future<void> openWebUpgrade(BuildContext context, {AppConfig? config}) async {
  final url = (config ?? sl<AppConfig>()).webUrl;
  final messenger = ScaffoldMessenger.of(context);
  final opened = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  if (!opened) messenger.showSnackBar(SnackBar(content: Text(context.l10n.couldntOpenWebsite)));
}

/// A "see plans / upgrade" button that follows the payment mode.
///
/// In the app it runs [onInApp] (the plans screen); in website mode it opens the website; when
/// payments are hidden it shows nothing at all, so no store build ever advertises a purchase.
class UpgradeButton extends StatelessWidget {
  final String inAppLabel;
  final VoidCallback onInApp;
  final AppConfig? config;

  const UpgradeButton({super.key, required this.inAppLabel, required this.onInApp, this.config});

  @override
  Widget build(BuildContext context) {
    final appConfig = config ?? sl<AppConfig>();

    return ListenableBuilder(
      listenable: appConfig,
      builder: (context, _) {
        switch (appConfig.paymentMode) {
          case PaymentMode.inApp:
          // The plans screen sells them as Google Play subscriptions in store mode
          case PaymentMode.store:
            return OutlinedButton.icon(
              onPressed: onInApp,
              icon: const Icon(Icons.workspace_premium_rounded, size: 18),
              label: Text(inAppLabel),
            );
          case PaymentMode.web:
            return OutlinedButton.icon(
              onPressed: () => openWebUpgrade(context, config: appConfig),
              icon: const Icon(Icons.open_in_new, size: 18),
              label: Text(context.l10n.upgradeOnWebsite),
            );
          case PaymentMode.hidden:
            return const SizedBox.shrink();
        }
      },
    );
  }
}
