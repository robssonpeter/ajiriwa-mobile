import '../../../../core/l10n/locale_controller.dart';
import 'package:flutter/material.dart';

/// Shows which CV an application will send, with a way to look at it and, for people with more
/// than one profile, to switch.
class ApplyCvCard extends StatelessWidget {
  /// The profile's title (or the candidate's name when it has none).
  final String profileName;

  /// Whether the account has other profiles to switch to.
  final bool canChange;

  final VoidCallback onPreview;
  final VoidCallback onChange;

  const ApplyCvCard({
    super.key,
    required this.profileName,
    required this.canChange,
    required this.onPreview,
    required this.onChange,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.description_outlined, color: scheme.secondary),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.l10n.cvYouWillSend, style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant)),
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
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onPreview,
                    style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
                    child: Text(context.l10n.preview),
                  ),
                ),
                if (canChange) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onChange,
                      style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
                      child: Text(context.l10n.change),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
