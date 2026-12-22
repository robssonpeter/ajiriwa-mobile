import '../l10n/locale_controller.dart';
import 'package:flutter/material.dart';

/// Asks whether to throw away edits. Returns true only if the user chooses to discard.
Future<bool> confirmDiscardChanges(
  BuildContext context, {
  String? title,
  String? message,
}) async {
  final discard = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title ?? context.l10n.discardChangesTitle),
      content: Text(message ?? context.l10n.discardChangesMessage),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(context.l10n.keepEditing),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: TextButton.styleFrom(foregroundColor: Theme.of(ctx).colorScheme.error),
          child: Text(context.l10n.discard),
        ),
      ],
    ),
  );
  return discard ?? false;
}

/// A [Form] that asks before it is closed with unsaved edits.
///
/// Drop-in for a [Form] inside a bottom sheet or dialog: once the user has typed in, or picked
/// from, any of its fields, back, a tap outside the sheet and the Android back gesture all ask
/// "Discard changes?" first. A programmatic `Navigator.pop` (after a successful save) is never
/// blocked.
///
/// Note: a sheet shown with `enableDrag: true` can still be dragged away without asking, so
/// sheets that use this should set `enableDrag: false`.
class GuardedForm extends StatefulWidget {
  final GlobalKey<FormState>? formKey;
  final Widget child;

  const GuardedForm({super.key, this.formKey, required this.child});

  @override
  State<GuardedForm> createState() => _GuardedFormState();
}

class _GuardedFormState extends State<GuardedForm> {
  bool _dirty = false;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await confirmDiscardChanges(context) && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Form(
        key: widget.formKey,
        onChanged: () {
          if (!_dirty) setState(() => _dirty = true);
        },
        child: widget.child,
      ),
    );
  }
}
