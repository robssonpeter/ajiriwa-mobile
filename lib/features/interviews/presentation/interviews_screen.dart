import 'decline_interview_dialog.dart';
import 'interview_invite_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/di/injection_container.dart' as di;
import '../../../core/l10n/locale_controller.dart';
import '../../../core/widgets/company_logo.dart';
import '../domain/interview.dart';
import 'interview_prep_sheet.dart';
import 'interviews_cubit.dart';
import '../../../core/widgets/app_loader.dart';

/// Interviews the candidate has been invited to: coming up, waiting for details, and past.
class InterviewsScreen extends StatelessWidget {
  const InterviewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => InterviewsCubit(di.sl())..load(),
      child: const _InterviewsView(),
    );
  }
}

class _InterviewsView extends StatelessWidget {
  const _InterviewsView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.myInterviews)),
      body: BlocBuilder<InterviewsCubit, InterviewsState>(
        builder: (context, state) => ContentReveal(
          ready: state is! InterviewsLoading,
          child: Builder(builder: (context) {
          return switch (state) {
            InterviewsLoading() =>
              const Center(child: AppLoader()),
            InterviewsFailed(:final message) => _Failed(message: message),
            InterviewsLoaded() => RefreshIndicator(
                onRefresh: () => context.read<InterviewsCubit>().load(),
                child: _Loaded(state: state),
              ),
          };
        })),
      ),
    );
  }
}

class _Failed extends StatelessWidget {
  final String message;
  const _Failed({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(
                onPressed: () => context.read<InterviewsCubit>().load(),
                child: Text(context.l10n.retry)),
          ],
        ),
      ),
    );
  }
}

class _Loaded extends StatelessWidget {
  final InterviewsLoaded state;
  const _Loaded({required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final groups = state.groups;

    if (groups.isEmpty && state.invites.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(32),
        children: [
          const SizedBox(height: 48),
          Icon(Icons.event_available_outlined,
              size: 56, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 16),
          Text(l10n.noInterviewsTitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(l10n.noInterviewsMessage,
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ],
      );
    }

    Widget section(String title, List<Interview> items) => items.isEmpty
        ? const SizedBox.shrink()
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
                child:
                    Text(title, style: Theme.of(context).textTheme.titleSmall),
              ),
              for (final interview in items)
                InterviewCard(interview: interview, state: state),
            ],
          );

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      children: [
        // Times an employer offered: answering these comes first, they expire
        if (state.invites.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
            child: Text(l10n.interviewsChooseTime, style: Theme.of(context).textTheme.titleSmall),
          ),
          for (final invite in state.invites) InterviewInviteCard(invite: invite, state: state),
        ],
        section(l10n.interviewsUpcoming, groups.upcoming),
        section(l10n.interviewsAwaitingDetails, groups.awaitingDetails),
        section(l10n.interviewsPast, groups.past),
      ],
    );
  }
}

String typeLabel(BuildContext context, Interview interview) =>
    switch (interview.type) {
      1 => context.l10n.interviewTypeFaceToFace,
      2 => context.l10n.interviewTypePhone,
      3 => context.l10n.interviewTypeVirtual,
      _ => interview.typeLabel,
    };

/// "Thursday, 24 December 2026" in the app's language (the server's wording is always English).
String interviewDateLabel(BuildContext context, DateTime date) =>
    DateFormat.yMMMMEEEEd(Localizations.localeOf(context).toString()).format(date);

/// "Today", "Tomorrow" or "In 3 days"; nothing once the day has passed.
String? countdownLabel(BuildContext context, Interview interview,
    {DateTime? now}) {
  final starts = interview.startsAt;
  if (starts == null) return null;
  final days = daysUntil(starts, now: now);
  if (days < 0) return null;
  if (days == 0) return context.l10n.interviewToday;
  if (days == 1) return context.l10n.interviewTomorrow;
  return context.l10n.interviewInDays(days);
}

class InterviewCard extends StatelessWidget {
  final Interview interview;
  final InterviewsLoaded state;

  const InterviewCard(
      {super.key, required this.interview, required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final muted = TextStyle(color: scheme.onSurfaceVariant, fontSize: 13);
    final countdown =
        interview.done ? null : countdownLabel(context, interview);
    final confirming = state.confirming.contains(interview.applicationId);
    final confirmError = state.confirmErrors[interview.applicationId];
    final isPast = interview.done ||
        (interview.startsAt != null &&
            interview.startsAt!
                .isBefore(DateTime.now().subtract(const Duration(hours: 2))));

    final when = [
      if (interview.startsAt != null)
        interviewDateLabel(context, interview.startsAt!)
      else if (interview.formattedDate.isNotEmpty)
        interview.formattedDate,
      if (interview.hasTime && interview.startsAt != null)
        TimeOfDay.fromDateTime(interview.startsAt!).format(context),
    ].join(' · ');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CompanyLogo(
                    url: interview.companyLogo,
                    name: interview.companyName,
                    size: 44),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(interview.jobTitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleSmall),
                      const SizedBox(height: 2),
                      Text(interview.companyName, style: muted),
                    ],
                  ),
                ),
                if (countdown != null)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(countdown,
                        style: TextStyle(
                            color: scheme.onPrimaryContainer,
                            fontSize: 12,
                            fontWeight: FontWeight.w600)),
                  ),
              ],
            ),
            if (when.isNotEmpty) ...[
              const SizedBox(height: 12),
              _line(context, Icons.calendar_today_outlined, when),
            ],
            if (interview.source == InterviewSource.scheduled) ...[
              const SizedBox(height: 6),
              _line(context, _typeIcon(interview.type),
                  typeLabel(context, interview)),
              if (interview.venue != null) ...[
                const SizedBox(height: 6),
                _line(context, Icons.place_outlined, interview.venue!),
              ],
              if (interview.notes != null) ...[
                const SizedBox(height: 6),
                _line(context, Icons.notes_outlined, interview.notes!),
              ],
            ],
            if (interview.source == InterviewSource.emailDetected) ...[
              const SizedBox(height: 8),
              Text(l10n.interviewDateFromEmail, style: muted),
            ],
            if (interview.source == InterviewSource.pendingDetails) ...[
              const SizedBox(height: 12),
              Text(
                  interview.selfReported
                      ? l10n.interviewSelfReported
                      : l10n.interviewDetailsPending,
                  style: muted),
            ],
            if (interview.declined) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(Icons.event_busy_outlined, size: 16, color: scheme.error),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(l10n.interviewDeclinedNote,
                        style: TextStyle(color: scheme.error, fontSize: 13, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ] else if (interview.confirmed) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(Icons.check_circle_outline,
                      size: 16, color: scheme.primary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(l10n.interviewConfirmed,
                        style: TextStyle(
                            color: scheme.primary,
                            fontSize: 13,
                            fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ],
            if (confirmError != null) ...[
              const SizedBox(height: 6),
              Text(confirmError,
                  style: TextStyle(color: scheme.error, fontSize: 12)),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (!isPast &&
                    !interview.confirmed &&
                    interview.source != InterviewSource.pendingDetails)
                  FilledButton(
                    onPressed: confirming
                        ? null
                        : () =>
                            context.read<InterviewsCubit>().confirm(interview),
                    style:
                        FilledButton.styleFrom(minimumSize: const Size(0, 44)),
                    child: Text(confirming
                        ? l10n.interviewConfirming
                        : l10n.interviewConfirmAttend),
                  ),
                // Open to anyone with an interview still ahead, confirmed or not: it is also how to cancel
                if (!isPast && !interview.declined && interview.source != InterviewSource.pendingDetails)
                  OutlinedButton(
                    onPressed: state.declining.contains(interview.applicationId)
                        ? null
                        : () => showDeclineInterview(context, interview),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 44),
                      foregroundColor: scheme.error,
                      side: BorderSide(color: scheme.error.withOpacity(0.6)),
                    ),
                    child: Text(l10n.interviewCantAttend),
                  ),
                if (!isPast && interview.meetingLink != null)
                  OutlinedButton.icon(
                    onPressed: () => launchUrl(
                        Uri.parse(interview.meetingLink!),
                        mode: LaunchMode.externalApplication),
                    icon: const Icon(Icons.videocam_outlined, size: 18),
                    label: Text(l10n.interviewJoin),
                    style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 44)),
                  ),
                if (!isPast && interview.canPrepare)
                  OutlinedButton.icon(
                    onPressed: () => showInterviewPrep(context, interview),
                    icon: const Icon(Icons.psychology_outlined, size: 18),
                    label: Text(l10n.interviewPrepare),
                    style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 44)),
                  ),
                if (interview.applicationId > 0)
                  TextButton(
                    onPressed: () =>
                        context.push('/application/${interview.applicationId}'),
                    style: TextButton.styleFrom(minimumSize: const Size(0, 44)),
                    child: Text(l10n.interviewViewApplication),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static IconData _typeIcon(int? type) => switch (type) {
        1 => Icons.business_outlined,
        2 => Icons.phone_outlined,
        3 => Icons.videocam_outlined,
        _ => Icons.event_outlined,
      };

  Widget _line(BuildContext context, IconData icon, String text) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon,
              size: 16, color: Theme.of(context).colorScheme.onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
        ],
      );
}
