import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_controller.dart';
import '../../domain/entities/application_details.dart';

/// The conversation with the employer on an application: what they wrote, what it amounts to
/// (an interview invitation, a rejection, ...), and anything they are waiting for.
class EmployerRepliesCard extends StatelessWidget {
  final List<EmployerReply> replies;

  const EmployerRepliesCard({super.key, required this.replies});

  @override
  Widget build(BuildContext context) {
    if (replies.isEmpty) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.l10n.employerMessages, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            for (var i = 0; i < replies.length; i++) ...[
              if (i > 0) const Divider(height: 24),
              EmployerReplyTile(reply: replies[i]),
            ],
          ],
        ),
      ),
    );
  }
}

/// One message, with its full text behind a "Show full message" toggle.
class EmployerReplyTile extends StatefulWidget {
  final EmployerReply reply;

  const EmployerReplyTile({super.key, required this.reply});

  @override
  State<EmployerReplyTile> createState() => _EmployerReplyTileState();
}

class _EmployerReplyTileState extends State<EmployerReplyTile> {
  bool _expanded = false;

  String? _outcomeLabel(BuildContext context) {
    final l10n = context.l10n;
    switch (widget.reply.outcome.toLowerCase()) {
      case 'interview':
        return l10n.replyInterview;
      case 'rejected':
      case 'rejection':
        return l10n.replyRejected;
      case 'offer':
      case 'hired':
      case 'selected':
        return l10n.replyOffer;
      case 'shortlisted':
      case 'shortlist':
        return l10n.replyShortlisted;
      case 'acknowledged':
      case 'acknowledgement':
        return l10n.replyAcknowledged;
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final reply = widget.reply;
    final scheme = Theme.of(context).colorScheme;
    final outcome = _outcomeLabel(context);
    final who = reply.fromCandidate ? context.l10n.youLabel : reply.fromName;
    final when = reply.receivedAt == null ? '' : MaterialLocalizations.of(context).formatMediumDate(reply.receivedAt!);
    final headline = reply.summary.isNotEmpty ? reply.summary : reply.subject;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '$who${when.isEmpty ? '' : ' · $when'}',
                style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
              ),
            ),
            if (outcome != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: scheme.secondary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(outcome, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: scheme.secondary)),
              ),
          ],
        ),
        if (headline.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(headline, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, height: 1.35)),
        ],
        if (reply.actionRequired.isNotEmpty) ...[
          const SizedBox(height: 8),
          // Urgent while fresh; a request from weeks ago (an interview long past) no longer shouts red.
          Builder(builder: (context) {
            final stale = reply.receivedAt != null &&
                DateTime.now().difference(reply.receivedAt!) > const Duration(days: 14);
            return Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: stale ? scheme.surfaceContainerHighest : scheme.errorContainer.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '${context.l10n.actionNeeded}: ${reply.actionRequired}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: stale ? FontWeight.w400 : FontWeight.w600,
                  color: stale ? scheme.onSurfaceVariant : null,
                ),
              ),
            );
          }),
        ],
        if (reply.body.isNotEmpty) ...[
          if (_expanded) ...[
            const SizedBox(height: 8),
            SelectableText(reply.body, style: const TextStyle(fontSize: 14, height: 1.45)),
          ],
          TextButton(
            onPressed: () => setState(() => _expanded = !_expanded),
            style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 40), alignment: Alignment.centerLeft),
            child: Text(_expanded ? context.l10n.hideFullMessage : context.l10n.showFullMessage),
          ),
        ],
      ],
    );
  }
}
