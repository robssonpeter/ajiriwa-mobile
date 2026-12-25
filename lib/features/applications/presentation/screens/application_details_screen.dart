import '../../../../l10n/app_localizations.dart';
import '../../../../core/l10n/time_ago.dart';
import 'package:intl/intl.dart';
import '../../domain/utils/attachment_kind.dart';
import 'attachment_viewer_screen.dart';
import '../../domain/utils/application_status.dart';
import '../widgets/employer_replies_card.dart';
import '../../../../core/l10n/locale_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/utils/deadline.dart';
import '../../../../core/widgets/company_logo.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../jobs/domain/entities/job_details.dart';
import '../../domain/entities/application_details.dart';
import '../bloc/application_details_bloc.dart';
import '../widgets/draft_application_bar.dart';
import '../bloc/application_details_event.dart';
import '../bloc/application_details_state.dart';
import '../../../../core/widgets/app_loader.dart';

/// Application details screen - displays application details and allows withdrawal
class ApplicationDetailsScreen extends StatefulWidget {
  /// Job details
  final JobDetails? jobDetails;

  /// Application ID
  final int? applicationId;

  /// Constructor
  const ApplicationDetailsScreen({
    Key? key,
    this.jobDetails,
    this.applicationId,
  }) : super(key: key);

  /// Opens an application on top of the current page. Pages outside the bottom tabs (the job
  /// page) cannot push the tab route /application/:id: it would land in the hidden tab
  /// navigator and show a blank page. Completes with true when it was withdrawn.
  static Future<bool?> open(NavigatorState navigator, int applicationId) {
    return navigator.push<bool>(
      MaterialPageRoute(builder: (_) => ApplicationDetailsScreen(applicationId: applicationId)),
    );
  }

  @override
  State<ApplicationDetailsScreen> createState() => _ApplicationDetailsScreenState();
}

class _ApplicationDetailsScreenState extends State<ApplicationDetailsScreen> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ApplicationDetailsBloc>(
      create: (_) {
        final bloc = sl<ApplicationDetailsBloc>();
        if (widget.applicationId != null) {
          bloc.add(LoadApplicationDetailsEvent(widget.applicationId!));
        }
        return bloc;
      },
      child: BlocConsumer<ApplicationDetailsBloc, ApplicationDetailsState>(
        listener: (context, state) {
          if (state is ApplicationWithdrawn) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(context.l10n.applicationWithdrawn),
                backgroundColor: Colors.green,
              ),
            );
            // true tells the list to drop it
            Navigator.of(context).pop(true);
          } else if (state is ApplicationWithdrawFailed) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: Colors.red),
            );
          } else if (state is ApplicationDetailsError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(context.l10n.errorWithMessage(state.message)),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(
              title: Text(context.l10n.applicationDetails),
            ),
            body: _buildContent(context, state),
            bottomNavigationBar: _buildDraftBar(context, state),
          );
        },
      ),
    );
  }

  Widget? _buildDraftBar(BuildContext context, ApplicationDetailsState state) {
    if (state is! ApplicationDetailsLoaded) return null;
    final details = state.applicationDetails;
    final isDraft = details.applicationStatus == 'Drafted' || details.status == 0;
    if (!isDraft) return null;

    return DraftApplicationBar(
      job: details.job,
      onContinue: (slug) => context.push('/job/$slug?apply=1'),
    );
  }

  Widget _buildContent(BuildContext context, ApplicationDetailsState state) => ContentReveal(ready: !(state is ApplicationDetailsInitial || state is ApplicationDetailsLoading), child: _buildContentInner(context, state));

  Widget _buildContentInner(BuildContext context, ApplicationDetailsState state) {
    if (state is ApplicationDetailsInitial || state is ApplicationDetailsLoading) {
      return _buildSkeletonLoader();
    } else if (state is ApplicationWithdrawing) {
      return const Center(child: AppLoader());
    } else if (state is ApplicationDetailsError) {
      return EmptyState(
        icon: Icons.error_outline,
        title: context.l10n.couldntLoadApplication,
        message: context.l10n.checkConnection,
        actionLabel: context.l10n.tryAgain,
        onAction: () {
          if (widget.applicationId != null) {
            context.read<ApplicationDetailsBloc>().add(
                  LoadApplicationDetailsEvent(widget.applicationId!),
                );
          }
        },
      );
    } else if (state is ApplicationDetailsLoaded) {
      return _buildBody(context, state.applicationDetails);
    } else if (state is InterviewPrepLoading) {
      return _buildBody(context, state.applicationDetails);
    } else if (state is InterviewPrepLoaded) {
      return _buildBody(context, state.applicationDetails);
    } else if (state is InterviewPrepError) {
      return _buildBody(context, state.applicationDetails);
    } else if (state is ApplicationWithdrawFailed) {
      return _buildBody(context, state.applicationDetails);
    }

    // Fallback
    return Center(child: Text(context.l10n.somethingWentWrong));
  }

  Widget _buildBody(BuildContext context, ApplicationDetails applicationDetails) {
    final state = context.watch<ApplicationDetailsBloc>().state;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Job title and company
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildCompanyLogo(applicationDetails.job.company),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          applicationDetails.job.title,
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, height: 1.25),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          applicationDetails.job.company.name,
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Application status
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.applicationStatusTitle,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _buildStatusIcon(applicationDetails.status),
                      const SizedBox(width: 8),
                      Text(
                        // The server's word ("Selected") in the app's language
                        localizedApplicationStatus(context.l10n, applicationDetails.status),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: _getStatusColor(applicationDetails.status),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    context.l10n.applicationIdLabel('${applicationDetails.id}'),
                    style: TextStyle(
                      fontSize: 14,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${applicationDetails.applicationStatus == 'Drafted' ? context.l10n.draftSavedLabel : context.l10n.appliedOnShort}: ${applicationDetails.applicationDateTime} (${applicationDetails.timeAgo})',
                    style: TextStyle(
                      fontSize: 14,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // What the employer has said
          if (applicationDetails.replies.isNotEmpty) ...[
            EmployerRepliesCard(replies: applicationDetails.replies),
            const SizedBox(height: 16),
          ],

          // Cover letter
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.coverLetter,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildCoverLetterContent(applicationDetails.coverLetter),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Attached documents
          if (applicationDetails.attachments.isNotEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.attachedDocuments,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ..._buildDocumentsList(applicationDetails.attachments),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),

          // Screening questions and answers
          if (applicationDetails.screeningResponses.isNotEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.screeningQuestions,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ..._buildScreeningQuestions(applicationDetails.screeningResponses),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),

          // Status history - only show if there are logs
          if (applicationDetails.logs.isNotEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.statusHistory,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Every recorded step with its own date, newest first (it showed only the current
                    // status, dated when the application was sent).
                    for (final entry in _historyEntries(context, applicationDetails))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              margin: const EdgeInsets.only(top: 5, right: 8),
                              decoration: BoxDecoration(
                                color: entry.$3 ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.outline,
                                shape: BoxShape.circle,
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(entry.$1, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                  if (entry.$2.isNotEmpty)
                                    Text(
                                      entry.$2,
                                      style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 14),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),

          // Interview schedule card
          if (applicationDetails.schedule != null)
            _buildInterviewCard(context, applicationDetails.schedule, state),
          const SizedBox(height: 16),

          // No employer notes in the API response
          const SizedBox(height: 24),

          // Withdraw: only while the employer has not acted on the application (the server says so)
          if (applicationDetails.canWithdraw)
            SizedBox(
              width: double.infinity,
              height: 52.0,
              child: OutlinedButton(
                onPressed: state is ApplicationWithdrawing
                    ? null
                    : () => _showWithdrawConfirmation(context, applicationDetails.id),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                ),
                child: Text(
                  context.l10n.withdrawApplication,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInterviewCard(
    BuildContext context,
    dynamic schedule,
    ApplicationDetailsState state,
  ) {
    final Map<String, dynamic> s =
        schedule is Map<String, dynamic> ? schedule : {};
    final typeLabels = {1: context.l10n.interviewFaceToFace, 2: context.l10n.interviewTelephone, 3: context.l10n.interviewVirtual};
    final interviewType = typeLabels[s['interview_type']] ?? context.l10n.interview;
    final date = s['date'] ?? '';
    final time = s['time'] ?? '';
    final venue = s['venue'];
    final meetingLink = s['meeting_link'];
    final scheduleId = s['id'] as int?;

    final isPrepLoading = state is InterviewPrepLoading;
    final prepData = state is InterviewPrepLoaded ? state.prepData : null;
    final prepError = state is InterviewPrepError ? state.message : null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.event, color: Colors.purple),
                const SizedBox(width: 8),
                Text(
                  context.l10n.interviewScheduled,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoRow(Icons.category, interviewType),
            if (date.isNotEmpty) _buildInfoRow(Icons.calendar_today, '$date at $time'),
            if (venue != null && venue.toString().isNotEmpty)
              _buildInfoRow(Icons.location_on, venue.toString()),
            if (meetingLink != null && meetingLink.toString().isNotEmpty)
              _buildInfoRow(Icons.videocam, context.l10n.virtualMeetingLink),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 8),
            const Text(
              'AI Interview Preparation',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 8),
            if (prepData != null) ...[
              _buildPrepSection(context.l10n.preparationTips, Icons.lightbulb_outline,
                  _toStringList(prepData['tips']), Colors.blue),
              const SizedBox(height: 12),
              _buildPrepSection(context.l10n.likelyQuestions, Icons.help_outline,
                  _toStringList(prepData['likely_questions']), Colors.orange),
              const SizedBox(height: 12),
              _buildPrepSection(context.l10n.questionsToAsk, Icons.question_answer_outlined,
                  _toStringList(prepData['questions_to_ask']), Colors.green),
              const SizedBox(height: 12),
              if (scheduleId != null)
                TextButton.icon(
                  onPressed: isPrepLoading
                      ? null
                      : () => context.read<ApplicationDetailsBloc>().add(
                            GenerateInterviewPrepEvent(scheduleId, refresh: true),
                          ),
                  icon: const Icon(Icons.refresh, size: 16),
                  label: Text(context.l10n.refreshTips),
                ),
            ] else if (prepError != null) ...[
              Text(context.l10n.errorWithMessage('$prepError'),
                  style: TextStyle(color: Colors.red.shade600)),
              const SizedBox(height: 8),
              if (scheduleId != null)
                ElevatedButton.icon(
                  onPressed: () => context.read<ApplicationDetailsBloc>().add(
                        GenerateInterviewPrepEvent(scheduleId),
                      ),
                  icon: const Icon(Icons.refresh),
                  label: Text(context.l10n.retry),
                ),
            ] else if (isPrepLoading) ...[
              Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Column(
                    children: [
                      AppLoader(),
                      SizedBox(height: 8),
                      Text(context.l10n.generatingTips),
                    ],
                  ),
                ),
              ),
            ] else ...[
              Text(
                context.l10n.tipsIntro,
                style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 13),
              ),
              const SizedBox(height: 12),
              if (scheduleId != null)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => context.read<ApplicationDetailsBloc>().add(
                          GenerateInterviewPrepEvent(scheduleId),
                        ),
                    icon: const Icon(Icons.auto_awesome),
                    label: Text(context.l10n.generatePrepTips),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Theme.of(context).colorScheme.onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
        ],
      ),
    );
  }

  Widget _buildPrepSection(
      String title, IconData icon, List<String> items, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Text(title,
                style: TextStyle(
                    fontWeight: FontWeight.w600, color: color, fontSize: 13)),
          ],
        ),
        const SizedBox(height: 6),
        ...items.asMap().entries.map(
              (e) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${e.key + 1}. ',
                        style: TextStyle(
                            color: color, fontWeight: FontWeight.bold)),
                    Expanded(
                        child: Text(e.value,
                            style: const TextStyle(fontSize: 13))),
                  ],
                ),
              ),
            ),
      ],
    );
  }

  List<String> _toStringList(dynamic value) {
    if (value == null) return [];
    if (value is List) return value.map((e) => e.toString()).toList();
    return [];
  }

  List<Widget> _buildDocumentsList(List<ApplicationAttachment> attachments) {
    return attachments.map<Widget>((attachment) {
      IconData iconData;
      switch (attachment.category) {
        case 1: // Resume
          iconData = Icons.description;
          break;
        case 3: // Certificate
          iconData = Icons.card_membership;
          break;
        case 2: // Portfolio
          iconData = Icons.work;
          break;
        default:
          iconData = Icons.insert_drive_file;
      }

      final kind = AttachmentKind.of(fileName: attachment.media.fileName, url: attachment.mediaUrl);
      final details = [
        if (attachment.institution.trim().isNotEmpty) attachment.institution.trim(),
        if (attachment.completionDate.trim().isNotEmpty) context.l10n.attachmentCompleted(attachment.completionDate.trim()),
      ].join(' • ');

      Future<void> open() async {
        final url = Uri.tryParse(attachment.mediaUrl);
        final web = url != null && (url.scheme == 'https' || url.scheme == 'http');
        // PDFs and pictures open here, with pinch-zoom; anything else goes to an app that can read it.
        if (web && kind != AttachmentKind.other) {
          await Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => AttachmentViewerScreen(url: attachment.mediaUrl, title: attachment.name, kind: kind),
          ));
          return;
        }
        final canOpen = url != null && await canLaunchUrl(url);
        if (canOpen) {
          await launchUrl(url, mode: LaunchMode.externalApplication);
        } else if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.l10n.cannotOpenFile(attachment.name))),
          );
        }
      }

      return ListTile(
        leading: Icon(iconData, color: Colors.blue),
        title: Text(attachment.name),
        subtitle: details.isEmpty ? null : Text(details),
        trailing: IconButton(
          tooltip: context.l10n.viewFile,
          icon: Icon(kind == AttachmentKind.other ? Icons.open_in_new : Icons.visibility_outlined, color: Colors.blue),
          onPressed: open,
        ),
        onTap: open,
      );
    }).toList();
  }

  // Status history method removed as it's no longer used

  Widget _buildStatusIcon(int statusCode) {
    final fallback = Theme.of(context).colorScheme.onSurfaceVariant;
    return Icon(applicationStatusIcon(statusCode), color: applicationStatusColor(statusCode, fallback));
  }

  Color _getStatusColor(int statusCode) => applicationStatusColor(statusCode, Theme.of(context).colorScheme.onSurfaceVariant);

  List<Widget> _buildScreeningQuestions(List<ScreeningResponse> screeningResponses) {
    return screeningResponses.map<Widget>((response) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              response.question,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              response.response,
              style: const TextStyle(fontSize: 16),
            ),
            const Divider(),
          ],
        ),
      );
    }).toList();
  }

  Widget _buildCompanyLogo(ApplicationCompany? company) {
    return CompanyLogo(url: company?.logoUrl, name: company?.name, size: 56);
  }

  /// Builds the cover letter content widget based on whether the content is HTML or plain text
  Widget _buildCoverLetterContent(String content) {
    // Check if the content appears to be HTML
    bool isHtml = _isHtmlContent(content);

    if (isHtml) {
      // Render HTML content
      return Html(
        data: content,
        style: {
          "body": Style(
            fontSize: FontSize(16),
            margin: Margins.zero,
            padding: HtmlPaddings.zero,
          ),
          "p": Style(
            margin: Margins.only(bottom: 8),
          ),
        },
      );
    } else {
      // Render plain text with newlines converted to line breaks
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: _buildTextWithLineBreaks(content),
      );
    }
  }

  /// Determines if the content is likely HTML
  bool _isHtmlContent(String content) {
    // Simple check for common HTML tags
    final htmlTagPattern = RegExp(r'<\s*\w+[^>]*>|<\s*/\s*\w+\s*>');
    return htmlTagPattern.hasMatch(content);
  }

  /// Builds a list of Text widgets with line breaks for plain text
  List<Widget> _buildTextWithLineBreaks(String text) {
    if (text.isEmpty) {
      return [const Text('')];
    }

    // Split the text by newlines
    final lines = text.split('\n');

    // Create a Text widget for each line
    return lines.map((line) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8.0),
        child: Text(
          line,
          style: const TextStyle(fontSize: 16),
        ),
      );
    }).toList();
  }

  void _showWithdrawConfirmation(BuildContext context, int applicationId) {
    // The dialog sits above the screen's BlocProvider, so its own context cannot find the bloc
    final bloc = context.read<ApplicationDetailsBloc>();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.withdrawApplication),
        content: Text(
          context.l10n.withdrawConfirm,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: Text(context.l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              bloc.add(WithdrawApplicationEvent(applicationId));
            },
            child: Text(
              context.l10n.withdraw,
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  /// Build a skeleton loading UI for application details
  Widget _buildSkeletonLoader() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Skeleton(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Job title placeholder
            Container(
              width: 250,
              height: 24,
              color: Theme.of(context).colorScheme.surface,
            ),
            const SizedBox(height: 8),

            // Company name and location placeholder
            Row(
              children: [
                // Company logo placeholder
                CircleAvatar(
                  radius: 24,
                  backgroundColor: Colors.white,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Company name placeholder
                      Container(
                        width: 150,
                        height: 18,
                        color: Theme.of(context).colorScheme.surface,
                      ),
                      const SizedBox(height: 4),
                      // Location placeholder
                      Container(
                        width: 120,
                        height: 16,
                        color: Theme.of(context).colorScheme.surface,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Application status card placeholder
            Card(
              child: Container(
                width: double.infinity,
                height: 120,
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Status title placeholder
                    Container(
                      width: 150,
                      height: 18,
                      color: Theme.of(context).colorScheme.surface,
                    ),
                    const SizedBox(height: 8),
                    // Status row placeholder
                    Row(
                      children: [
                        // Status icon placeholder
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surface,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Status text placeholder
                        Container(
                          width: 80,
                          height: 16,
                          color: Theme.of(context).colorScheme.surface,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Application ID placeholder
                    Container(
                      width: 200,
                      height: 14,
                      color: Theme.of(context).colorScheme.surface,
                    ),
                    const SizedBox(height: 8),
                    // Applied date placeholder
                    Container(
                      width: 250,
                      height: 14,
                      color: Theme.of(context).colorScheme.surface,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Cover letter card placeholder
            Card(
              child: Container(
                width: double.infinity,
                height: 150,
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Cover letter title placeholder
                    Container(
                      width: 120,
                      height: 18,
                      color: Theme.of(context).colorScheme.surface,
                    ),
                    const SizedBox(height: 8),
                    // Cover letter content placeholder
                    Expanded(
                      child: Column(
                        children: [
                          Container(
                            width: double.infinity,
                            height: 14,
                            color: Theme.of(context).colorScheme.surface,
                          ),
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            height: 14,
                            color: Theme.of(context).colorScheme.surface,
                          ),
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            height: 14,
                            color: Theme.of(context).colorScheme.surface,
                          ),
                          const SizedBox(height: 8),
                          Container(
                            width: 200,
                            height: 14,
                            color: Theme.of(context).colorScheme.surface,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Attached documents card placeholder
            Card(
              child: Container(
                width: double.infinity,
                height: 150,
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Documents title placeholder
                    Container(
                      width: 180,
                      height: 18,
                      color: Theme.of(context).colorScheme.surface,
                    ),
                    const SizedBox(height: 8),
                    // Document items placeholder
                    Expanded(
                      child: ListView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: 3,
                        itemBuilder: (context, index) => ListTile(
                          leading: Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.surface,
                              shape: BoxShape.circle,
                            ),
                          ),
                          title: Container(
                            width: double.infinity,
                            height: 16,
                            color: Theme.of(context).colorScheme.surface,
                          ),
                          subtitle: Container(
                            width: 150,
                            height: 12,
                            color: Theme.of(context).colorScheme.surface,
                            margin: const EdgeInsets.only(top: 4),
                          ),
                          trailing: Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.surface,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Status history card placeholder
            Card(
              child: Container(
                width: double.infinity,
                height: 200,
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Status history title placeholder
                    Container(
                      width: 150,
                      height: 18,
                      color: Theme.of(context).colorScheme.surface,
                    ),
                    const SizedBox(height: 8),
                    // Status history items placeholder
                    Expanded(
                      child: ListView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: 3,
                        itemBuilder: (context, index) => Padding(
                          padding: const EdgeInsets.only(bottom: 16.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                margin: const EdgeInsets.only(top: 5, right: 8),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.surface,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 100,
                                      height: 16,
                                      color: Theme.of(context).colorScheme.surface,
                                    ),
                                    const SizedBox(height: 4),
                                    Container(
                                      width: 200,
                                      height: 14,
                                      color: Theme.of(context).colorScheme.surface,
                                    ),
                                    const SizedBox(height: 4),
                                    Container(
                                      width: double.infinity,
                                      height: 14,
                                      color: Theme.of(context).colorScheme.surface,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Employer notes card placeholder
            Card(
              child: Container(
                width: double.infinity,
                height: 120,
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Employer notes title placeholder
                    Container(
                      width: 150,
                      height: 18,
                      color: Theme.of(context).colorScheme.surface,
                    ),
                    const SizedBox(height: 8),
                    // Employer notes content placeholder
                    Container(
                      width: double.infinity,
                      height: 14,
                      color: Theme.of(context).colorScheme.surface,
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      height: 14,
                      color: Theme.of(context).colorScheme.surface,
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: 200,
                      height: 14,
                      color: Theme.of(context).colorScheme.surface,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Withdraw button placeholder
            Container(
              width: double.infinity,
              height: 56,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(4.0),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


/// The application's recorded steps as (title, date line, is newest), newest first. Falls back to the
/// current status when the server sent none it could read.
List<(String, String, bool)> _historyEntries(BuildContext context, dynamic details) {
  final l10n = context.l10n;
  final entries = <(String, String, DateTime?, int?)>[];
  for (final raw in (details.logs as List)) {
    if (raw is! Map) continue;
    final status = raw['status'];
    final label = '${raw['label'] ?? ''}'.trim();
    final title = status is num ? localizedApplicationStatus(l10n, status.toInt()) : label;
    if (title.isEmpty) continue;
    final at = DateTime.tryParse('${raw['created_at'] ?? ''}')?.toLocal();
    entries.add((title, at == null ? '${raw['log_date'] ?? ''}' : _historyDate(l10n, at), at, status is num ? status.toInt() : null));
  }
  entries.sort((a, b) => (b.$3 ?? DateTime(0)).compareTo(a.$3 ?? DateTime(0)));
  // Not every change is logged (Selected was missing): the current status always leads.
  final current = details.status as int?;
  if (entries.isNotEmpty && current != null && entries.first.$4 != current) {
    entries.insert(0, (localizedApplicationStatus(l10n, current), l10n.currentStatus, null, current));
  }
  if (entries.isEmpty) {
    return [
      (localizedApplicationStatus(l10n, details.status as int?), '${details.applicationDateTime} (${details.timeAgo})', true)
    ];
  }
  return [for (var i = 0; i < entries.length; i++) (entries[i].$1, entries[i].$2, i == 0)];
}

String _historyDate(AppLocalizations l10n, DateTime at) {
  final date = DateFormat('d MMM y, h:mm a', l10n.localeName).format(at);
  final ago = localizedAgo(l10n, at);
  // Past a few days "ago" is itself a date ("17/8/2026"): don't say it twice.
  return ago.contains('/') ? date : '$date ($ago)';
}
