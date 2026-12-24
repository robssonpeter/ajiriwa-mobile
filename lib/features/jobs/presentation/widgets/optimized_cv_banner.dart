import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_controller.dart';

/// On the apply screen when the candidate optimized their CV for this job (as on the website): the
/// optimized CV is sent instead of the profile, they can look at it, or go back to their usual CV.
class OptimizedCvBanner extends StatelessWidget {
  /// Whether the optimized CV will be sent.
  final bool useOptimized;
  final VoidCallback onView;
  final ValueChanged<bool> onUseOptimized;

  const OptimizedCvBanner({
    super.key,
    required this.useOptimized,
    required this.onView,
    required this.onUseOptimized,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final background = useOptimized ? scheme.primaryContainer : scheme.surfaceContainerHighest;
    final foreground = useOptimized ? scheme.onPrimaryContainer : scheme.onSurfaceVariant;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 4),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(useOptimized ? Icons.auto_fix_high_rounded : Icons.description_outlined, color: foreground, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  useOptimized ? l10n.applyOptimizedBanner : l10n.applyUsingNormalCv,
                  style: theme.textTheme.bodyMedium?.copyWith(color: foreground),
                ),
              ),
            ],
          ),
          Wrap(
            spacing: 4,
            children: [
              TextButton.icon(
                onPressed: onView,
                icon: const Icon(Icons.visibility_outlined, size: 18),
                label: Text(l10n.applyViewOptimized),
              ),
              TextButton(
                onPressed: () => onUseOptimized(!useOptimized),
                child: Text(useOptimized ? l10n.applyUseNormalCv : l10n.applyUseOptimizedAgain),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
