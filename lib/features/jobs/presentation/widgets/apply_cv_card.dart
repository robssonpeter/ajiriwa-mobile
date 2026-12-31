import '../../../../core/l10n/locale_controller.dart';
import 'package:flutter/material.dart';

import 'improved_tag.dart';

/// Shows which CV an application will send, with a way to look at it and, for people with more
/// than one profile, to switch. When the candidate optimized this profile for the job, it says the
/// optimized version goes (as on the website) and offers their usual CV instead.
class ApplyCvCard extends StatelessWidget {
  /// The profile's title (or the candidate's name when it has none).
  final String profileName;

  /// Whether the account has other profiles to switch to.
  final bool canChange;

  /// Whether an optimized version of this profile exists for the job.
  final bool hasOptimized;

  /// Whether that optimized version is the one being sent.
  final bool useOptimized;

  final VoidCallback onPreview;
  final VoidCallback onChange;
  final ValueChanged<bool>? onUseOptimized;

  /// Optimize the CV for this job (again), from the apply screen.
  final VoidCallback? onOptimizeAgain;

  /// The application analysis changed the CV for this job: tagged "Improved".
  final bool improved;

  const ApplyCvCard({
    super.key,
    required this.profileName,
    required this.canChange,
    required this.onPreview,
    required this.onChange,
    this.hasOptimized = false,
    this.useOptimized = false,
    this.onUseOptimized,
    this.onOptimizeAgain,
    this.improved = false,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final optimized = hasOptimized && useOptimized;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(optimized ? Icons.auto_fix_high_rounded : Icons.description_outlined,
                    color: optimized ? scheme.primary : scheme.secondary),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(optimized ? l10n.cvYouWillSendOptimized : l10n.cvYouWillSend,
                          style: TextStyle(fontSize: 13, color: optimized ? scheme.primary : scheme.onSurfaceVariant)),
                      const SizedBox(height: 2),
                      Text(
                        profileName,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (improved) const ImprovedTag(),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onPreview,
                    style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
                    child: Text(l10n.preview),
                  ),
                ),
                if (canChange) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onChange,
                      style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
                      child: Text(l10n.change),
                    ),
                  ),
                ],
              ],
            ),
            Wrap(
              spacing: 4,
              children: [
                if (hasOptimized && onUseOptimized != null)
                  TextButton.icon(
                    onPressed: () => onUseOptimized!(!useOptimized),
                    icon: Icon(useOptimized ? Icons.undo_rounded : Icons.auto_fix_high_rounded, size: 18),
                    label: Text(useOptimized ? l10n.applyUseNormalCv : l10n.applyUseOptimizedAgain),
                  ),
                if (onOptimizeAgain != null)
                  TextButton.icon(
                    onPressed: onOptimizeAgain,
                    icon: const Icon(Icons.auto_fix_high_rounded, size: 18),
                    label: Text(hasOptimized ? l10n.cvoOptimizeAgain : l10n.optimizeMyCv),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
