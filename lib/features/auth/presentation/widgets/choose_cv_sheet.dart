import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_controller.dart';

/// Asks which CV profile to apply with. Shows how complete each one is (when the server says),
/// so a person stopped by an incomplete profile can pick one that is ready. Resolves to the
/// chosen profile's id, or null when the sheet is closed or the current one is tapped.
Future<int?> showChooseCvSheet(
  BuildContext context, {
  required List<Map<String, dynamic>> profiles,
  required int? selectedId,
}) {
  return showModalBottomSheet<int>(
    context: context,
    builder: (sheetContext) => SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                context.l10n.applyWithWhichCv,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            for (final profile in profiles) _profileTile(sheetContext, profile, selectedId),
            const SizedBox(height: 8),
          ],
        ),
      ),
    ),
  );
}

Widget _profileTile(BuildContext context, Map<String, dynamic> profile, int? selectedId) {
  final id = profile['id'];
  final title = profile['title']?.toString();
  final completion = profile['completion_percentage'];
  final details = [
    if (title != null && title.isNotEmpty) title,
    if (completion is num) context.l10n.cvPercentComplete(completion.toInt()),
  ].join(' · ');

  // A nearly empty profile would send an empty CV: say so before it is picked.
  final tooIncomplete = completion is num && completion < 20;
  return ListTile(
    leading: const Icon(Icons.person_outline),
    title: Text(profile['label']?.toString() ?? 'CV #$id'),
    subtitle: details.isEmpty && !tooIncomplete
        ? null
        : Text(
            [if (details.isNotEmpty) details, if (tooIncomplete) context.l10n.cvTooIncompleteToApply].join('\n'),
            style: tooIncomplete ? TextStyle(color: Theme.of(context).colorScheme.error) : null,
          ),
    trailing: id == selectedId ? const Icon(Icons.check_circle) : null,
    onTap: () => Navigator.pop(context, id == selectedId || id is! int ? null : id),
  );
}
