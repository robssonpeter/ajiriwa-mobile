import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/locale_controller.dart';
import '../../../core/navigation/app_router.dart';

/// Shown when someone tries to download a CV that the CV assistant wrote and that is still a locked
/// draft: it unlocks when a plan is chosen, as on the website.
Future<void> showCvLockedDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: const Icon(Icons.lock_outline),
      title: Text(ctx.l10n.cvLockedTitle),
      content: Text(ctx.l10n.cvLockedDownloadMessage),
      actions: [
        TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(ctx.l10n.notNow)),
        FilledButton(
          onPressed: () {
            Navigator.of(ctx).pop();
            context.push(AppRouter.unlockCvPlansPath);
          },
          child: Text(ctx.l10n.cvaChoosePlan),
        ),
      ],
    ),
  );
}
