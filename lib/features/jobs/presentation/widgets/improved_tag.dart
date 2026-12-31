import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_controller.dart';

/// "✓ Improved": a part of the application the analysis changed, so it can be checked before sending.
class ImprovedTag extends StatelessWidget {
  const ImprovedTag({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: scheme.primary.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.check_rounded, size: 14, color: scheme.primary),
        const SizedBox(width: 4),
        Text(context.l10n.improvedTag,
            style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w700, fontSize: 12)),
      ]),
    );
  }
}
