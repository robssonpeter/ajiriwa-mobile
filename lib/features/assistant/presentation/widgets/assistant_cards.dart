import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_html/flutter_html.dart';

import '../../../payments/presentation/unlock_feature.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/closing_text.dart';
import '../../../../core/l10n/locale_controller.dart';
import '../../../../core/utils/deadline.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../applications/domain/utils/application_status.dart';
import '../../../jobs/domain/repositories/job_repository.dart';
import '../../domain/assistant_models.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../resume/presentation/screens/cv_pdf_preview_screen.dart';
import '../../data/cover_letter_pdf.dart';

/// What a card can ask the chat screen to do.
class CardActions {
  final void Function(String slug) openJob;
  final void Function(int applicationId) openApplication;
  final void Function(String message) send;
  final VoidCallback openPlans;

  /// Opened from an analysis fix: puts a text (the generated cover letter) into the application.
  final ValueChanged<String>? useText;

  const CardActions({
    required this.openJob,
    required this.openApplication,
    required this.send,
    required this.openPlans,
    this.useText,
  });
}

class AssistantCardView extends StatelessWidget {
  final AssistantCard card;
  final CardActions actions;

  const AssistantCardView({super.key, required this.card, required this.actions});

  @override
  Widget build(BuildContext context) {
    return switch (card) {
      JobsCard c => _JobsList(card: c, actions: actions),
      ApplicationsCard c => _ApplicationsList(card: c, actions: actions),
      TemplatesCard c => _Templates(card: c, actions: actions),
      CoverLetterCard c => _CoverLetter(card: c, onUse: actions.useText),
      AppliedCard c => _Applied(card: c, actions: actions),
      UpgradeCard c => _Upgrade(card: c, actions: actions),
    };
  }
}

class _JobsList extends StatelessWidget {
  final JobsCard card;
  final CardActions actions;

  const _JobsList({required this.card, required this.actions});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [for (final job in card.jobs) _JobTile(job: job, canSave: !card.saved, actions: actions)],
    );
  }
}

class _JobTile extends StatefulWidget {
  final AssistantJob job;
  final bool canSave;
  final CardActions actions;

  const _JobTile({required this.job, required this.canSave, required this.actions});

  @override
  State<_JobTile> createState() => _JobTileState();
}

class _JobTileState extends State<_JobTile> {
  bool _saved = false;
  bool _saving = false;

  Future<void> _save() async {
    final id = widget.job.id;
    if (id == null || _saving || _saved) return;
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final result = await sl<JobRepository>().saveJob(id);
    if (!mounted) return;
    result.fold(
      (_) {
        setState(() => _saving = false);
        messenger.showSnackBar(SnackBar(content: Text(l10n.assistantSaveFailed)));
      },
      (_) => setState(() {
        _saving = false;
        _saved = true;
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final job = widget.job;
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final closing = closingInfo(job.deadline);
    final details = [job.company, job.location].whereType<String>().join(' · ');

    return Card(
      margin: const EdgeInsets.only(top: 8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => widget.actions.openJob(job.slug),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(job.title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                    if (details.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(details, style: theme.textTheme.bodySmall),
                      ),
                    if (closing != null || job.matchLabel != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            if (job.matchLabel != null) _Pill(job.matchLabel!, color: theme.colorScheme.primary),
                            if (closing != null)
                              _Pill(
                                localizedClosing(l10n, closing, Localizations.localeOf(context).languageCode),
                                color: closing.urgent ? theme.colorScheme.error : theme.colorScheme.onSurfaceVariant,
                              ),
                          ],
                        ),
                      ),
                    if (job.reason != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(job.reason!,
                            style: theme.textTheme.bodySmall, maxLines: 3, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                ),
              ),
              if (widget.canSave && job.id != null)
                IconButton(
                  tooltip: l10n.saveJob,
                  onPressed: _saved ? null : _save,
                  icon: _saving
                      ? const AppLoader.inline()
                      : Icon(_saved ? Icons.bookmark : Icons.bookmark_border,
                          color: _saved ? theme.colorScheme.primary : null),
                )
              else
                const Padding(padding: EdgeInsets.all(12), child: Icon(Icons.chevron_right)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String text;
  final Color color;

  const _Pill(this.text, {required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color, fontSize: 12)),
    );
  }
}

class _ApplicationsList extends StatelessWidget {
  final ApplicationsCard card;
  final CardActions actions;

  const _ApplicationsList({required this.card, required this.actions});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Card(
      margin: const EdgeInsets.only(top: 8),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (i, a) in card.applications.indexed) ...[
            if (i > 0) const Divider(height: 1),
            ListTile(
              // The advert was removed: say so (it showed "—").
              title: Text((a.jobTitle?.trim().isNotEmpty ?? false) ? a.jobTitle! : context.l10n.jobNoLongerAvailable,
                  style: theme.textTheme.titleSmall),
              subtitle: Text(
                [a.company, applicationStateText(l10n, a), a.appliedOn].whereType<String>().join(' · '),
                style: theme.textTheme.bodySmall,
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: a.isDraft
                  ? (a.jobSlug == null ? null : () => actions.openJob(a.jobSlug!))
                  : (a.id == null ? null : () => actions.openApplication(a.id!)),
            ),
          ],
        ],
      ),
    );
  }
}

class _Templates extends StatelessWidget {
  final TemplatesCard card;
  final CardActions actions;

  const _Templates({required this.card, required this.actions});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return SizedBox(
      height: 196,
      child: ListView.separated(
        padding: const EdgeInsets.only(top: 8),
        scrollDirection: Axis.horizontal,
        itemCount: card.templates.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final t = card.templates[i];
          return InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: t.isCurrent ? null : () => actions.send(l10n.assistantUseTemplate(t.name)),
            child: SizedBox(
              width: 110,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 150,
                    width: 110,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: t.isCurrent ? theme.colorScheme.primary : theme.colorScheme.outlineVariant,
                        width: t.isCurrent ? 2 : 1,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: t.thumbnail == null
                        ? const Icon(Icons.description_outlined)
                        : Image.network(t.thumbnail!,
                            fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.description_outlined)),
                  ),
                  const SizedBox(height: 4),
                  Text(t.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodySmall),
                  if (t.isCurrent)
                    Text(l10n.assistantCurrentTemplate,
                        style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.primary, fontSize: 12)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CoverLetter extends StatefulWidget {
  final CoverLetterCard card;

  /// Opened from an analysis fix: "Use this" puts the letter (paragraphs kept) into the application.
  final ValueChanged<String>? onUse;

  const _CoverLetter({required this.card, this.onUse});

  @override
  State<_CoverLetter> createState() => _CoverLetterState();
}

class _CoverLetterState extends State<_CoverLetter> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final title =
        widget.card.jobTitle == null ? l10n.assistantCoverLetter : l10n.assistantCoverLetterFor(widget.card.jobTitle!);

    return Card(
      margin: const EdgeInsets.only(top: 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(Icons.mail_outline, size: 18, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Expanded(child: Text(title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700))),
            ]),
            const SizedBox(height: 8),
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: _open ? double.infinity : 160),
                child: ClipRect(
                  child: Html(
                    data: widget.card.html,
                    style: {
                      'body': Style(margin: Margins.zero, padding: HtmlPaddings.zero, fontSize: FontSize(15)),
                      'p': Style(margin: Margins.only(bottom: 8)),
                    },
                  ),
                ),
              ),
            ),
            Row(children: [
              TextButton(
                onPressed: () => setState(() => _open = !_open),
                child: Text(_open ? l10n.assistantShowLess : l10n.assistantShowAll),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: htmlToPlainText(widget.card.html)));
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.assistantCopied)));
                },
                icon: const Icon(Icons.copy, size: 18),
                label: Text(l10n.assistantCopy),
              ),
            ]),
            // As a PDF to attach or upload: for jobs applied for elsewhere, copying was all there was.
            if (widget.card.jobId != null)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => openCoverLetterPdf(context, html: widget.card.html, jobId: widget.card.jobId, jobTitle: widget.card.jobTitle),
                  icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                  label: Text(l10n.downloadPdf),
                ),
              ),
            if (widget.onUse != null)
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: FilledButton.icon(
                    onPressed: () => widget.onUse!(htmlToPlainText(widget.card.html)),
                    icon: const Icon(Icons.check_rounded, size: 18),
                    label: Text(l10n.fixUseThis),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// An application's state in the app's language: not sent yet, what the employer's reply said,
/// or where it is in the employer's pipeline. Falls back to the server's English words.
String? applicationStateText(AppLocalizations l10n, AssistantApplication a) {
  if (a.isDraft) return l10n.assistantDraft;
  switch (a.outcome) {
    case 'pending':
      return l10n.assistantOutcomePending;
    case 'acknowledged':
      return l10n.replyAcknowledged;
    case 'no_response':
      return l10n.assistantOutcomeNoResponse;
    case 'rejected':
      return l10n.replyRejected;
    case 'shortlisted':
      return l10n.replyShortlisted;
    case 'assessment':
      return l10n.assistantOutcomeAssessment;
    case 'interview':
      return l10n.replyInterview;
    case 'offer':
      return l10n.replyOffer;
    case 'hired':
      return l10n.assistantOutcomeHired;
    case 'withdrawn':
      return l10n.assistantOutcomeWithdrawn;
  }
  if (a.outcomeLabel != null) return a.outcomeLabel;
  return a.status == null ? null : localizedApplicationStatusName(l10n, a.status!);
}

/// The cover letter as plain text, paragraphs kept, for copying.
String htmlToPlainText(String html) {
  return html
      .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'</(p|div|li|h[1-6])>', caseSensitive: false), '\n\n')
      .replaceAll(RegExp(r'<[^>]+>'), '')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&amp;', '&')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll(RegExp(r'[ \t]+\n'), '\n')
      .replaceAll(RegExp(r'\n{3,}'), '\n\n')
      .trim();
}

class _Applied extends StatelessWidget {
  final AppliedCard card;
  final CardActions actions;

  const _Applied({required this.card, required this.actions});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Card(
      margin: const EdgeInsets.only(top: 8),
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(children: [
          Icon(Icons.check_circle, color: theme.colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              card.jobTitle == null ? l10n.assistantAppliedNoJob : l10n.assistantApplied(card.jobTitle!),
              style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.onPrimaryContainer),
            ),
          ),
          if (card.applicationId != null)
            TextButton(
              onPressed: () => actions.openApplication(card.applicationId!),
              child: Text(l10n.viewApplication),
            ),
        ]),
      ),
    );
  }
}

class _Upgrade extends StatelessWidget {
  final UpgradeCard card;
  final CardActions actions;

  const _Upgrade({required this.card, required this.actions});

  /// The cover letter writer for this job: the usual offer (pay once, or the plans), then asks again.
  Future<void> _buy(BuildContext context) async {
    final l10n = context.l10n;
    final unlocked = await offerFeatureUnlock(
      context,
      featureKey: card.feature!,
      featureName: l10n.featureAiCoverLetters,
      jobId: card.jobId,
      onSeePlans: actions.openPlans,
    );
    if (unlocked) actions.send(l10n.assistantWriteCoverLetterNow);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Card(
      margin: const EdgeInsets.only(top: 8),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(Icons.lock_outline, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Expanded(child: Text(l10n.assistantUpgradeTitle, style: theme.textTheme.titleSmall)),
            ]),
            const SizedBox(height: 6),
            Text(card.buyableForJob ? l10n.assistantCoverLetterLockedBody : l10n.assistantUpgradeBody,
                style: theme.textTheme.bodyMedium),
            const SizedBox(height: 8),
            card.buyableForJob
                ? FilledButton(onPressed: () => _buy(context), child: Text(l10n.assistantUnlockForJob))
                : FilledButton(onPressed: actions.openPlans, child: Text(l10n.viewPlans)),
          ],
        ),
      ),
    );
  }
}


/// The letter's PDF in the app's PDF viewer, with Share and Save.
void openCoverLetterPdf(BuildContext context, {required String html, required int? jobId, String? jobTitle}) {
  final l10n = context.l10n;
  Navigator.of(context).push(MaterialPageRoute(
    builder: (_) => CvPdfPreviewScreen(
      title: jobTitle == null ? l10n.assistantCoverLetter : l10n.assistantCoverLetterFor(jobTitle),
      saveFileName: coverLetterFileName(jobTitle),
      loadingText: l10n.preparingCoverLetterPdf,
      savedText: l10n.coverLetterSavedToPhone,
      loader: (_) => loadCoverLetterPdf(html: html, jobId: jobId, jobTitle: jobTitle),
      canLeaveApp: () async => true,
    ),
  ));
}
