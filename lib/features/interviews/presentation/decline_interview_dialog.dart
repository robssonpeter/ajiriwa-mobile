import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/l10n/locale_controller.dart';
import '../domain/interview.dart';
import 'interviews_cubit.dart';

/// "I can't attend": asks first (the employer is told), with an optional reason.
Future<void> showDeclineInterview(BuildContext context, Interview interview) async {
  final cubit = context.read<InterviewsCubit>();
  final messenger = ScaffoldMessenger.of(context);
  final done = context.l10n.interviewDeclineSent;

  final reason = await showDialog<String>(
    context: context,
    builder: (_) => _DeclineDialog(company: interview.companyName),
  );
  if (reason == null) return; // cancelled

  final ok = await cubit.decline(interview, reason: reason);
  if (ok) messenger.showSnackBar(SnackBar(content: Text(done)));
}

class _DeclineDialog extends StatefulWidget {
  final String company;
  const _DeclineDialog({required this.company});

  @override
  State<_DeclineDialog> createState() => _DeclineDialogState();
}

class _DeclineDialogState extends State<_DeclineDialog> {
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AlertDialog(
      title: Text(l10n.interviewDeclineTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.interviewDeclineMessage(widget.company.isEmpty ? l10n.interviewTheEmployer : widget.company)),
          const SizedBox(height: 16),
          TextField(
            controller: _reason,
            maxLength: 500,
            minLines: 2,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(border: const OutlineInputBorder(), labelText: l10n.interviewDeclineReasonLabel),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.cancel)),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_reason.text),
          style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
          child: Text(l10n.interviewDeclineConfirm),
        ),
      ],
    );
  }
}
