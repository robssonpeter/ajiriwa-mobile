import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_config.dart';
import '../../../core/di/injection_container.dart';
import '../../../core/l10n/locale_controller.dart';
import '../../../core/navigation/app_router.dart';
import '../../payments/presentation/upgrade_access.dart';

/// Where a locked CV (a CV assistant draft) can be unlocked in this build: the plans (paid in the
/// app, or through Google Play in store mode), the website, or nowhere when nothing is sold.
enum CvUnlockRoute { plans, website, none }

CvUnlockRoute cvUnlockRoute([AppConfig? config]) {
  switch ((config ?? sl<AppConfig>()).paymentMode) {
    case PaymentMode.inApp:
    // Plans are sold as Google Play subscriptions in store mode
    case PaymentMode.store:
      return CvUnlockRoute.plans;
    case PaymentMode.web:
      return CvUnlockRoute.website;
    case PaymentMode.hidden:
      return CvUnlockRoute.none;
  }
}

/// Goes where the CV can be unlocked: the plans screen, or the website. Does nothing in a store build.
void openCvUnlock(BuildContext context, {AppConfig? config}) {
  switch (cvUnlockRoute(config)) {
    case CvUnlockRoute.plans:
      context.push(AppRouter.unlockCvPlansPath);
    case CvUnlockRoute.website:
      openWebUpgrade(context, config: config);
    case CvUnlockRoute.none:
      break;
  }
}

/// Shown when someone tries to download a CV that the CV assistant wrote and that is still a locked
/// draft: it unlocks when a plan is chosen, as on the website. In a store build it only says so.
Future<void> showCvLockedDialog(BuildContext context, {AppConfig? config}) {
  final route = cvUnlockRoute(config);
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: const Icon(Icons.lock_outline),
      title: Text(ctx.l10n.cvLockedTitle),
      content: Text(route == CvUnlockRoute.none ? ctx.l10n.notSwitchedOn : ctx.l10n.cvLockedDownloadMessage),
      actions: [
        if (route == CvUnlockRoute.none)
          FilledButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(ctx.l10n.ok))
        else ...[
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(ctx.l10n.notNow)),
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              openCvUnlock(context, config: config);
            },
            child: Text(route == CvUnlockRoute.website ? ctx.l10n.upgradeOnWebsite : ctx.l10n.cvaChoosePlan),
          ),
        ],
      ],
    ),
  );
}
