import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/injection_container.dart' as di;
import '../../../core/l10n/locale_controller.dart';
import '../../../core/widgets/company_logo.dart';
import '../data/assessments_api.dart';
import '../domain/assessment.dart';
import '../../../core/widgets/app_loader.dart';

/// The timed assessments employers have invited the candidate to.
class AssessmentsScreen extends StatefulWidget {
  const AssessmentsScreen({super.key});

  @override
  State<AssessmentsScreen> createState() => _AssessmentsScreenState();
}

class _AssessmentsScreenState extends State<AssessmentsScreen> {
  List<AssessmentInvite>? _invites;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final invites = await di.sl<AssessmentsApi>().list();
      if (mounted) {
        setState(() {
          _invites = invites;
          _failed = false;
        });
      }
    } catch (_) {
      if (mounted && _invites == null) setState(() => _failed = true);
    }
  }

  Future<void> _open(AssessmentInvite invite) async {
    await context.push('/assessments/${invite.token}');
    if (mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final invites = _invites;

    Widget body;
    if (invites == null) {
      body = _failed
          ? Center(child: ElevatedButton(onPressed: _load, child: Text(l10n.retry)))
          : const Center(child: AppLoader());
    } else if (invites.isEmpty) {
      body = ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(32),
        children: [
          const SizedBox(height: 48),
          Icon(Icons.assignment_outlined, size: 56, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 16),
          Text(l10n.noAssessmentsTitle, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(l10n.noAssessmentsMessage,
              textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ],
      );
    } else {
      final now = DateTime.now();
      final todo = invites.where((i) => i.canTake(now: now)).toList();
      final done = invites.where((i) => i.status == AssessmentStatus.completed).toList();
      final missed = invites.where((i) => !i.canTake(now: now) && i.status != AssessmentStatus.completed).toList();

      Widget section(String title, List<AssessmentInvite> items) => items.isEmpty
          ? const SizedBox.shrink()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
                  child: Text(title, style: Theme.of(context).textTheme.titleSmall),
                ),
                for (final invite in items) _InviteCard(invite: invite, onTap: () => _open(invite)),
              ],
            );

      body = ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          section(l10n.assessmentsToDo, todo),
          section(l10n.assessmentsDone, done),
          section(l10n.assessmentsMissed, missed),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.myAssessments)),
      body: RefreshIndicator(onRefresh: _load, child: ContentReveal(ready: invites != null, child: body)),
    );
  }
}

String statusLabel(BuildContext context, AssessmentInvite invite, {DateTime? now}) {
  final l10n = context.l10n;
  return switch (invite.status) {
    AssessmentStatus.inProgress => l10n.assessmentStatusInProgress,
    AssessmentStatus.completed => l10n.assessmentStatusCompleted,
    AssessmentStatus.pending => invite.canTake(now: now) ? l10n.assessmentStatusPending : l10n.assessmentStatusExpired,
    _ => l10n.assessmentStatusExpired,
  };
}

class _InviteCard extends StatelessWidget {
  final AssessmentInvite invite;
  final VoidCallback onTap;
  const _InviteCard({required this.invite, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final muted = TextStyle(color: scheme.onSurfaceVariant, fontSize: 13);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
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
                        Text(invite.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleSmall),
                        const SizedBox(height: 2),
                        Text([invite.jobTitle, invite.companyName].where((p) => p.isNotEmpty).join(' · '), style: muted),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: invite.status == AssessmentStatus.inProgress ? scheme.primaryContainer : scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(statusLabel(context, invite), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 16,
                runSpacing: 4,
                children: [
                  _fact(context, Icons.timer_outlined, l10n.assessmentMinutes(invite.timeLimitMinutes)),
                  _fact(context, Icons.help_outline, l10n.assessmentQuestionsCount(invite.questionCount)),
                  // The deadline, on the card as on the intro screen (it was only there).
                  if (invite.status != AssessmentStatus.completed && invite.expiresAt != null)
                    _fact(
                      context,
                      Icons.event_outlined,
                      l10n.assessmentDueBy(
                          DateFormat.yMMMd(Localizations.localeOf(context).toString()).format(invite.expiresAt!.toLocal())),
                    ),
                  if (invite.status == AssessmentStatus.completed && invite.pendingReview)
                    _fact(context, Icons.hourglass_top_outlined, l10n.assessmentBeingMarked)
                  else if (invite.status == AssessmentStatus.completed && invite.scorePercent != null)
                    _fact(context, Icons.emoji_events_outlined, l10n.assessmentScore(invite.scorePercent!)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fact(BuildContext context, IconData icon, String text) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Theme.of(context).colorScheme.onSurfaceVariant),
          const SizedBox(width: 6),
          // Wraps on narrow screens (the deadline line overflowed).
          Flexible(child: Text(text, style: const TextStyle(fontSize: 13))),
        ],
      );
}
