import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/locale_controller.dart';
import '../../../core/widgets/company_logo.dart';
import '../domain/interview_invite.dart';
import 'interviews_cubit.dart';

/// "{Company} offered these times": one card per invitation, with a button that opens the picker.
class InterviewInviteCard extends StatelessWidget {
  final InterviewInvite invite;
  final InterviewsLoaded state;

  const InterviewInviteCard({super.key, required this.invite, required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final expires = invite.expiresAt;
    final error = state.bookErrors[invite.token];

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: scheme.primaryContainer.withOpacity(0.35),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CompanyLogo(url: invite.companyLogo, name: invite.companyName, size: 44),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(invite.jobTitle, maxLines: 2, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleSmall),
                      const SizedBox(height: 2),
                      Text(invite.companyName, style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13)),
                    ],
                  ),
                ),
              ],
            ),
            if (expires != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.schedule, size: 16, color: scheme.onSurfaceVariant),
                  const SizedBox(width: 8),
                  Expanded(child: Text(l10n.interviewChooseBefore(DateFormat.yMMMd(locale).format(expires)), style: const TextStyle(fontSize: 14))),
                ],
              ),
            ],
            if (invite.notes != null) ...[
              const SizedBox(height: 8),
              Text(invite.notes!, style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13, height: 1.4)),
            ],
            if (error != null) ...[
              const SizedBox(height: 8),
              Text(error, style: TextStyle(color: scheme.error, fontSize: 13)),
            ],
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => showInterviewSlotPicker(context, invite),
              style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
              child: Text(l10n.interviewChooseTimeButton),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Thursday, 24 December 2026" and "10:00", in the app's language, from what the employer offered.
String slotDayLabel(BuildContext context, InterviewSlot slot) =>
    slot.day == null ? context.l10n.interviewTimeToBeConfirmed : DateFormat.yMMMMEEEEd(Localizations.localeOf(context).toString()).format(slot.day!);

String slotTimeLabel(BuildContext context, InterviewSlot slot) {
  if (!slot.hasTime) return slot.rawTime;
  return TimeOfDay(hour: slot.hour!, minute: slot.minute!).format(context);
}

Future<void> showInterviewSlotPicker(BuildContext context, InterviewInvite invite) {
  final cubit = context.read<InterviewsCubit>();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => BlocProvider.value(value: cubit, child: InterviewSlotPicker(invite: invite)),
  );
}

class InterviewSlotPicker extends StatefulWidget {
  final InterviewInvite invite;
  const InterviewSlotPicker({super.key, required this.invite});

  @override
  State<InterviewSlotPicker> createState() => _InterviewSlotPickerState();
}

class _InterviewSlotPickerState extends State<InterviewSlotPicker> {
  int? _chosen;

  Future<void> _book() async {
    final index = _chosen;
    if (index == null) return;
    final cubit = context.read<InterviewsCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final booked = context.l10n.interviewBooked;

    final ok = await cubit.book(widget.invite, index);
    if (!mounted) return;
    Navigator.of(context).pop();
    if (ok) messenger.showSnackBar(SnackBar(content: Text(booked)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final state = context.watch<InterviewsCubit>().state;
    final booking = state is InterviewsLoaded && state.booking == widget.invite.token;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      builder: (context, controller) => Column(
        children: [
          Expanded(
            child: ListView(
              controller: controller,
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              children: [
                Text(l10n.interviewChooseTimeTitle, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 6),
                Text('${widget.invite.jobTitle} · ${widget.invite.companyName}', style: TextStyle(color: scheme.onSurfaceVariant)),
                const SizedBox(height: 4),
                Text(l10n.interviewChooseTimeIntro(widget.invite.companyName), style: TextStyle(color: scheme.onSurfaceVariant, height: 1.4)),
                const SizedBox(height: 16),
                for (final slot in widget.invite.slots) _SlotTile(slot: slot, selected: _chosen == slot.index, onTap: () => setState(() => _chosen = slot.index)),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: (_chosen == null || booking) ? null : _book,
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
                  child: booking ? Text(l10n.interviewBooking) : Text(l10n.interviewBookThis),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SlotTile extends StatelessWidget {
  final InterviewSlot slot;
  final bool selected;
  final VoidCallback onTap;

  const _SlotTile({required this.slot, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final typeText = switch (slot.type) {
      1 => l10n.interviewTypeFaceToFace,
      2 => l10n.interviewTypePhone,
      3 => l10n.interviewTypeVirtual,
      _ => slot.typeLabel,
    };
    final where = slot.venue ?? slot.meetingLink;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: selected ? scheme.primaryContainer : scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: selected ? scheme.primary : scheme.outlineVariant, width: selected ? 2 : 1),
        ),
        child: InkWell(
          onTap: onTap,
          customBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(selected ? Icons.radio_button_checked : Icons.radio_button_unchecked, color: selected ? scheme.primary : scheme.outline),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(slotDayLabel(context, slot), style: const TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 2),
                      Text([slotTimeLabel(context, slot), typeText].where((p) => p.isNotEmpty).join(' · ')),
                      if (where != null) ...[
                        const SizedBox(height: 2),
                        Text(where, style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13)),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
