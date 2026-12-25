import '../../../assistant/presentation/assistant_screen.dart';
import '../../domain/utils/external_visit.dart';
import '../../../../core/widgets/sign_in_required.dart';
import '../../../../core/l10n/locale_controller.dart';
import 'package:flutter/material.dart';
import '../../domain/utils/job_text.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:html/dom.dart' as dom;
import '../../../../core/navigation/app_router.dart';
import '../../../../core/utils/deadline.dart';
import '../../../../core/widgets/company_logo.dart';
import '../../../../core/theme/app_theme.dart';

import '../../../../core/di/injection_container.dart';
import '../../domain/entities/job_details.dart';
import '../../domain/entities/job_screening.dart';
import '../../presentation/bloc/job_state.dart';
import '../../presentation/bloc/job_event.dart';
import '../bloc/bloc.dart' hide JobSavingState, JobUnsavingState, ToggleJobSavedEvent;
import '../widgets/apply_button.dart';
import 'apply_screen.dart';
import 'web_view_screen.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/l10n/job_type.dart';
import '../../../../core/analytics/activity_tracker.dart';

/// Job view screen - displays job details
class JobViewScreen extends StatelessWidget {
  /// Job slug
  final String slug;

  /// Start the apply flow as soon as the job has loaded (used to continue a draft application).
  final bool startApply;

  /// Constructor
  const JobViewScreen({
    Key? key,
    required this.slug,
    this.startApply = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Load the job once when the screen opens, not on every rebuild.
    return _RunOnce(
      onInit: () => context.read<JobBloc>().add(LoadJobDetailsEvent(slug)),
      child: _buildScreen(context),
    );
  }

  /// Save and Share, within thumb reach of the job and without going back to the list.
  List<Widget> _buildAppBarActions(BuildContext context, JobLoaded jobState) {
    final job = jobState.jobDetails;
    final busy = jobState is JobSavingState || jobState is JobUnsavingState;

    return [
      // Ask the assistant about this job ("am I a good fit?", a cover letter, ...)
      if (isSignedIn(context))
        IconButton(
          tooltip: context.l10n.assistantAskAboutJob,
          icon: const Icon(Icons.auto_awesome),
          onPressed: () => AssistantScreen.open(
            context,
            location: AppRouter.jobViewPath.replaceFirst(':slug', job.slug),
            jobTitle: job.title,
          ),
        ),
      IconButton(
        tooltip: job.isSaved ? context.l10n.removeFromSaved : context.l10n.saveJob,
        // Saved reads as saved: the brand colour, and a short confirmation (it went grey, silently).
        icon: Icon(job.isSaved ? Icons.bookmark : Icons.bookmark_border,
            color: job.isSaved ? Theme.of(context).colorScheme.primary : null),
        onPressed: busy
            ? null
            : () {
                if (!isSignedIn(context)) {
                  showSignInRequired(context);
                  return;
                }
                context.read<JobBloc>().add(ToggleJobSavedEvent(jobId: job.id, isSaved: job.isSaved));
                ActivityTracker.instance.track(job.isSaved ? 'job_unsaved' : 'job_saved', props: {'job_id': job.id, 'from': 'job'});
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(SnackBar(
                    duration: const Duration(seconds: 2),
                    content: Text(job.isSaved
                        ? context.l10n.jobRemovedFromSaved(job.title)
                        : context.l10n.jobAddedToSaved(job.title)),
                  ));
              },
      ),
      IconButton(
        tooltip: context.l10n.shareJob,
        icon: const Icon(Icons.share_outlined),
        onPressed: () => SharePlus.instance.share(
          ShareParams(
            text: jobShareText(title: job.title, company: job.company.name, slug: job.slug),
            subject: job.title,
          ),
        ),
      ),
    ];
  }

  Widget _buildScreen(BuildContext context) {
    return BlocProvider<ApplyBloc>(
      create: (_) => sl<ApplyBloc>(),
      child: _StartApplyWhenLoaded(
        enabled: startApply,
        child: BlocBuilder<JobBloc, JobState>(
          builder: (context, jobState) {
            return BlocConsumer<ApplyBloc, ApplyState>(
              listener: (context, applyState) {
                // Handle apply state changes
                if (applyState is ApplyFlowRequired) {
                  _handleApplyFlow(context, applyState);
                } else if (applyState is ApplySuccess) {
                  context.read<JobBloc>().add(JobAppliedEvent(applyState.applicationId));
                } else if (applyState is ApplyFailure) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(context.l10n.errorWithMessage(applyState.message)),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              builder: (context, applyState) {
                return Scaffold(
                  appBar: AppBar(
                    title: Text(context.l10n.jobDetailsTitle),
                    actions: [
                      if (jobState is JobLoaded) ..._buildAppBarActions(context, jobState),
                    ],
                  ),
                  body: _buildBody(context, jobState),
                  // Show the apply button at the bottom of the screen when job details are loaded
                  bottomNavigationBar: jobState is JobLoaded
                      ? DecoratedBox(
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surface,
                            border: Border(
                                top: BorderSide(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .outlineVariant)),
                          ),
                          child: SafeArea(
                            top: false,
                            child: Padding(
                              padding:
                                  const EdgeInsets.fromLTRB(16, 12, 16, 12),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _buildApplyButtonWithValidation(
                                      context, jobState.jobDetails),
                                  const SizedBox(height: 8),
                                  OutlinedButton.icon(
                                    onPressed: () async {
                                      if (!isSignedIn(context)) {
                                        showSignInRequired(context);
                                        return;
                                      }
                                      final applyBloc = context.read<ApplyBloc>();
                                      final jobId = jobState.jobDetails.id;
                                      // "Apply with this CV" there comes back as true: start applying,
                                      // and the apply screen uses that optimized CV.
                                      final apply = await context.push<bool>(
                                        AppRouter.cvOptimizationPath,
                                        extra: {
                                          'jobId': jobId,
                                          'jobTitle': jobState.jobDetails.title,
                                          'companyName': jobState.jobDetails.company.name,
                                        },
                                      );
                                      if (apply == true) applyBloc.add(ApplyEligibilityRequested(jobId));
                                    },
                                    icon: const Icon(
                                        Icons.auto_fix_high_rounded,
                                        size: 18),
                                    label:
                                        Text(context.l10n.optimizeCvForJob),
                                    style: OutlinedButton.styleFrom(
                                      minimumSize:
                                          const Size(double.infinity, 46),
                                      textStyle: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 16),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      : null,
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, JobState state) => ContentReveal(ready: state is JobLoaded || state is JobError, child: _buildBodyInner(context, state));

  Widget _buildBodyInner(BuildContext context, JobState state) {
    if (state is JobLoading) {
      return _buildSkeletonJobDetails(context);
    } else if (state is JobLoaded) {
      appLogger.d(state);
      return _buildJobDetails(context, state.jobDetails);
    } else if (state is JobError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              context.l10n.errorWithMessage(state.message),
              style: const TextStyle(color: Colors.red),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                context.read<JobBloc>().add(LoadJobDetailsEvent(slug));
              },
              child: Text(context.l10n.retry),
            ),
          ],
        ),
      );
    } else {
      // Initial state, show skeleton loading
      return _buildSkeletonJobDetails(context);
    }
  }

  /// Build skeleton loading UI for job details
  Widget _buildSkeletonJobDetails(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Skeleton(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Company name and logo
            Row(
              children: [
                // Company logo placeholder
                CircleAvatar(
                  backgroundColor: Colors.white,
                  radius: 24,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Company name placeholder
                      Container(
                        width: 200,
                        height: 20,
                        color: Theme.of(context).colorScheme.surface,
                      ),
                      const SizedBox(height: 4),
                      // Location placeholder
                      Container(
                        width: 150,
                        height: 16,
                        color: Theme.of(context).colorScheme.surface,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Job details card placeholder
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Job type row
                    _buildSkeletonDetailRow(context),
                    // Deadline row
                    _buildSkeletonDetailRow(context),
                    // Salary row (optional)
                    _buildSkeletonDetailRow(context),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Job description title placeholder
            Container(
              width: 150,
              height: 24,
              color: Theme.of(context).colorScheme.surface,
            ),
            const SizedBox(height: 8),

            // Job description content placeholder - multiple paragraph lines
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Paragraph 1
                  Container(
                    width: double.infinity,
                    height: 16,
                    color: Theme.of(context).colorScheme.surface,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    height: 16,
                    color: Theme.of(context).colorScheme.surface,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: MediaQuery.of(context).size.width * 0.7,
                    height: 16,
                    color: Theme.of(context).colorScheme.surface,
                  ),
                  const SizedBox(height: 24),

                  // Paragraph 2
                  Container(
                    width: double.infinity,
                    height: 16,
                    color: Theme.of(context).colorScheme.surface,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    height: 16,
                    color: Theme.of(context).colorScheme.surface,
                  ),
                  const SizedBox(height: 24),

                  // Bullet points
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.only(top: 4, right: 8),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          shape: BoxShape.circle,
                        ),
                      ),
                      Expanded(
                        child: Container(
                          height: 16,
                          color: Theme.of(context).colorScheme.surface,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.only(top: 4, right: 8),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          shape: BoxShape.circle,
                        ),
                      ),
                      Expanded(
                        child: Container(
                          height: 16,
                          color: Theme.of(context).colorScheme.surface,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.only(top: 4, right: 8),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          shape: BoxShape.circle,
                        ),
                      ),
                      Expanded(
                        child: Container(
                          height: 16,
                          color: Theme.of(context).colorScheme.surface,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Paragraph 3
                  Container(
                    width: double.infinity,
                    height: 16,
                    color: Theme.of(context).colorScheme.surface,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: MediaQuery.of(context).size.width * 0.5,
                    height: 16,
                    color: Theme.of(context).colorScheme.surface,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  /// Build skeleton detail row for job details card
  Widget _buildSkeletonDetailRow(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Label placeholder
          Container(
            width: 100,
            height: 16,
            color: Theme.of(context).colorScheme.surface,
          ),
          const SizedBox(width: 16),
          // Value placeholder
          Expanded(
            child: Container(
              height: 16,
              color: Theme.of(context).colorScheme.surface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJobDetails(BuildContext context, JobDetails jobDetails) {
    final salary =
        (jobDetails.minSalary != null || jobDetails.maxSalary != null)
            ? _formatSalary(context, jobDetails.minSalary, jobDetails.maxSalary)
            : null;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title, company and key facts
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildCompanyLogo(jobDetails.company),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              jobDetails.title,
                              style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  height: 1.25),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              jobDetails.company.name,
                              style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildFactChip(context, Icons.location_on_outlined,
                          jobDetails.location),
                      _buildFactChip(
                          context, Icons.work_outline, localizedJobType(context.l10n, jobDetails.type.name)),
                      if (jobDetails.deadline.isNotEmpty)
                        _buildFactChip(context, Icons.event_outlined,
                            context.l10n.closesOnDay(_prettyDate(context, jobDetails.deadline))),
                      if (salary != null)
                        _buildFactChip(
                            context, Icons.payments_outlined, salary),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Applied for elsewhere (a website, or the advert's own instructions): the in-app apply
          // screen, where "Write it for me" lives, never opens, so the help is offered here.
          if (isSignedIn(context) && const {'url', 'description'}.contains(jobDetails.applyMethod.toLowerCase()))
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: _PrepareApplicationCard(job: jobDetails),
            ),

          Text(context.l10n.aboutThisJob,
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Html(
                data: stripLeadingTitle(jobDetails.description, jobDetails.title),
                onLinkTap: (String? url, Map<String, String> attributes,
                    dom.Element? element) {
                  if (url != null) {
                    _openLink(context, url);
                  }
                },
                style: {
                  "body": Style(
                    fontSize: FontSize(16.0),
                    lineHeight: LineHeight(1.5),
                    margin: Margins.zero,
                    padding: HtmlPaddings.zero,
                  ),
                  "h1": Style(
                      fontSize: FontSize(22.0), fontWeight: FontWeight.w800),
                  "h2": Style(
                      fontSize: FontSize(19.0), fontWeight: FontWeight.w800),
                  "h3": Style(
                      fontSize: FontSize(17.0), fontWeight: FontWeight.w700),
                  "p": Style(
                      margin: Margins.only(bottom: 14),
                      fontSize: FontSize(16.0)),
                  "ul": Style(margin: Margins.only(bottom: 14)),
                  "li": Style(
                      margin: Margins.only(bottom: 8),
                      fontSize: FontSize(16.0)),
                },
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildFactChip(BuildContext context, IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Theme.of(context).colorScheme.secondary),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onSurface),
            ),
          ),
        ],
      ),
    );
  }

  /// 2027-01-15 -> 15 Jan 2027; anything unparseable is shown as given.
  String _prettyDate(BuildContext context, String value) {
    final date = DateTime.tryParse(value);
    if (date == null) return value;
    const english = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    const swahili = ['Jan', 'Feb', 'Mac', 'Apr', 'Mei', 'Jun', 'Jul', 'Ago', 'Sep', 'Okt', 'Nov', 'Des'];
    final months = Localizations.localeOf(context).languageCode == 'sw' ? swahili : english;
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _money(int amount) => amount
      .toString()
      .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',');

  String _formatSalary(BuildContext context, int? minSalary, int? maxSalary) {
    if (minSalary != null && maxSalary != null) {
      return '${_money(minSalary)} – ${_money(maxSalary)}';
    } else if (minSalary != null) {
      return context.l10n.fromAmount(_money(minSalary));
    } else if (maxSalary != null) {
      return context.l10n.upToAmount(_money(maxSalary));
    } else {
      return context.l10n.notSpecified;
    }
  }

  Widget _buildCompanyLogo(CompanyDetails company) {
    return CompanyLogo(
        url: company.logoUrl ?? company.logo, name: company.name, size: 56);
  }

  /// Opens a link from the job description. A web page opens inside the app, with back,
  /// forward and reload, like the employer's application site does; mail, phone and other
  /// links open in the app made for them.
  Future<void> _openLink(BuildContext context, String url) async {
    if (opensInApp(url)) {
      final host = Uri.tryParse(url)?.host ?? url;
      await Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => WebViewScreen(url: url, title: host)),
      );
      return;
    }

    try {
      if (!await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication)) {
        throw Exception('Could not launch $url');
      }
    } catch (e) {
      appLogger.d('Error launching URL: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.couldNotLaunch(url))));
      }
    }
  }

  /// Handle different apply flows based on the state
  void _handleApplyFlow(BuildContext context, ApplyFlowRequired state) {
    appLogger.d('_handleApplyFlow called with state mode: ${state.mode}');

    final jobId = context.read<JobBloc>().state is JobLoaded
        ? (context.read<JobBloc>().state as JobLoaded).jobDetails.id
        : 0;

    appLogger.d('JobId: $jobId');

    if (jobId == 0) {
      appLogger.d(context.l10n.jobDetailsNotLoaded);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.jobDetailsNotLoaded),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    appLogger.d("the state variable is right below here");
    appLogger.d(state);

    switch (state.mode) {
      case 'ajiriwa':
        appLogger.d('Calling _showAjiriwaApplyFlow');
        _showAjiriwaApplyFlow(context, jobId, state.screening);
        break;
      case 'external_url':
        appLogger.d('Calling _showExternalUrlApplyFlow');
        _showExternalUrlApplyFlow(context, jobId);
        break;
      case 'instructions':
        appLogger.d('Calling _showInstructionsApplyFlow');
        _showInstructionsApplyFlow(context, jobId);
        break;
      case 'email':
        appLogger.d('Calling _showEmailApplyFlow');
        _showEmailApplyFlow(context, jobId);
        break;
      default:
        appLogger.d('Unknown apply mode: ${state.mode}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Unknown apply mode: ${state.mode}'),
            backgroundColor: Colors.red,
          ),
        );
    }
  }

  /// Show Ajiriwa in-app application flow
  void _showAjiriwaApplyFlow(
      BuildContext context, int jobId, JobScreening? screening) {
    // We don't need to check if screening is null anymore
    // The screening questions will be loaded in the ApplyScreen if needed

    final jobDetails = context.read<JobBloc>().state is JobLoaded
        ? (context.read<JobBloc>().state as JobLoaded).jobDetails
        : null;

    if (jobDetails == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.jobDetailsNotAvailable),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Capture the ApplyBloc instance before navigating
    final applyBloc = BlocProvider.of<ApplyBloc>(context);

    // Get the selected candidate ID if available
    int? selectedCandidateId;
    final applyState = applyBloc.state;
    if (applyState is CandidatesLoaded) {
      selectedCandidateId = applyState.selectedCandidateId;
    }

    // Navigate to the Apply screen; back on the job, fetch it again so a draft saved there
    // turns Apply Now into Continue application
    final jobBloc = context.read<JobBloc>();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => BlocProvider.value(
          value: applyBloc,
          child: ApplyScreen(
            slug: jobDetails.slug,
            applicationMethod: 'ajiriwa',
            screening: screening,
            candidateId: selectedCandidateId,
          ),
        ),
      ),
    ).then((_) {
      if (!jobBloc.isClosed) jobBloc.add(RefreshJobDetailsEvent(jobDetails.slug));
    });
  }

  /// Show external URL application flow
  void _showExternalUrlApplyFlow(BuildContext context, int jobId) {
    appLogger.d('_showExternalUrlApplyFlow called with jobId: $jobId');

    final jobDetails = context.read<JobBloc>().state is JobLoaded
        ? (context.read<JobBloc>().state as JobLoaded).jobDetails
        : null;

    appLogger.d('JobDetails: $jobDetails');
    appLogger.d('ApplicationUrl: ${jobDetails?.applicationUrl}');
    appLogger.d('ApplyMethod: ${jobDetails?.applyMethod}');

    if (jobDetails == null || jobDetails.applicationUrl == null) {
      appLogger.d(context.l10n.applicationUrlMissing);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.applicationUrlMissing),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Get the ApplyBloc
    final applyBloc = context.read<ApplyBloc>();

    // Get the selected candidate ID if available
    int? selectedCandidateId;
    final applyState = applyBloc.state;
    if (applyState is CandidatesLoaded) {
      selectedCandidateId = applyState.selectedCandidateId;
    }

    // Record external click before opening URL
    appLogger.d('Recording external click');
    applyBloc.add(
        ApplyExternalClickRecorded(jobId, candidateId: selectedCandidateId));

    // Record apply intent and navigate directly to WebViewScreen
    appLogger.d('Recording apply intent');
    applyBloc.add(
      ApplyExternalIntentRecorded(
        jobId: jobId,
        mode: 'external_url',
        candidateId: selectedCandidateId,
      ),
    );

    // Navigate to WebViewScreen with jobId
    // We'll pass the applicationId as null for now, and the WebViewScreen will handle it
    appLogger.d(
        'Navigating to WebViewScreen with URL: ${jobDetails.applicationUrl!}');
    try {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => BlocProvider.value(
            value: applyBloc, // Pass the same ApplyBloc instance
            child: WebViewScreen(
              url: jobDetails.applicationUrl!,
              title: context.l10n.jobApplicationTitle,
              jobId: jobId,
              applicationId: null, // We don't have the applicationId yet
            ),
          ),
        ),
      );
      appLogger.d('Navigation to WebViewScreen completed');
    } catch (e) {
      appLogger.d('Error navigating to WebViewScreen: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.errorWithMessage('$e')),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  /// Show instructions-based application flow
  void _showInstructionsApplyFlow(BuildContext context, int jobId) {
    final jobDetails = context.read<JobBloc>().state is JobLoaded
        ? (context.read<JobBloc>().state as JobLoaded).jobDetails
        : null;

    if (jobDetails == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.jobDetailsNotAvailable),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Show a bottom sheet with instructions
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.l10n.applicationInstructions,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            // Show job description as instructions
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8.0),
              ),
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height *
                    0.5, // Limit height to 50% of screen
              ),
              child: SingleChildScrollView(
                child: Html(
                  data: jobDetails.description,
                  onLinkTap: (String? url, Map<String, String> attributes,
                      dom.Element? element) {
                    if (url != null) {
                      _openLink(context, url);
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                // Get the ApplyBloc
                final applyBloc = context.read<ApplyBloc>();

                // Get the selected candidate ID if available
                int? selectedCandidateId;
                final applyState = applyBloc.state;
                if (applyState is CandidatesLoaded) {
                  selectedCandidateId = applyState.selectedCandidateId;
                }

                // Record apply intent
                applyBloc.add(
                  ApplyExternalIntentRecorded(
                    jobId: jobId,
                    mode: 'instructions',
                    notes: context.l10n.appliedViaInstructions,
                    candidateId: selectedCandidateId,
                  ),
                );
                Navigator.of(context).pop();
              },
              child: Text(context.l10n.followedInstructions),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(context.l10n.cancel),
            ),
          ],
        ),
      ),
    );
  }

  /// Build apply button with validation
  Widget _buildApplyButtonWithValidation(
      BuildContext context, JobDetails jobDetails) {
    // Validate job details
    if (jobDetails.id <= 0) {
      // Invalid job ID, show error button
      return SizedBox(
        width: double.infinity,
        height: 56.0,
        child: ElevatedButton(
          onPressed: null, // Disabled
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            backgroundColor: Theme.of(context).colorScheme.outlineVariant,
          ),
          child: Text(
            context.l10n.invalidJobId,
            style: TextStyle(fontSize: 18, color: Colors.red),
          ),
        ),
      );
    }

    // Job details are valid, use the ApplyButton widget
    return ApplyButton(jobDetails: jobDetails);
  }

  /// Show email application flow
  void _showEmailApplyFlow(BuildContext context, int jobId) {
    final jobDetails = context.read<JobBloc>().state is JobLoaded
        ? (context.read<JobBloc>().state as JobLoaded).jobDetails
        : null;

    if (jobDetails == null || jobDetails.applicationEmail == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.applicationEmailMissing),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Capture the ApplyBloc instance before navigating
    final applyBloc = BlocProvider.of<ApplyBloc>(context);

    // Get the selected candidate ID if available
    int? selectedCandidateId;
    final applyState = applyBloc.state;
    if (applyState is CandidatesLoaded) {
      selectedCandidateId = applyState.selectedCandidateId;
    }

    // Navigate directly to the Apply screen without showing a dialog (see _showAjiriwaApplyFlow
    // for the refresh on return)
    final jobBloc = context.read<JobBloc>();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => BlocProvider.value(
          value: applyBloc,
          child: ApplyScreen(
            slug: jobDetails.slug,
            applicationMethod: 'email',
            screening: null, // No screening questions for email applications
            candidateId: selectedCandidateId,
          ),
        ),
      ),
    ).then((_) {
      if (!jobBloc.isClosed) jobBloc.add(RefreshJobDetailsEvent(jobDetails.slug));
    });
  }

  /// Show success dialog after successful application
  void _showSuccessDialog(BuildContext context, ApplySuccess state) {
    // Capture the ApplyBloc instance before showing the dialog
    final applyBloc = BlocProvider.of<ApplyBloc>(context);
    // Capture the JobBloc instance to refresh job details
    final jobBloc = BlocProvider.of<JobBloc>(context);

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.applicationSubmitted),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.l10n.applicationSubmittedSuccess),
            const SizedBox(height: 8),
            Text(context.l10n.applicationIdLabel('${state.applicationId}')),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              // Reset the apply state using the captured bloc instance
              applyBloc.add(const ApplyReset());

              // If this is an Ajiriwa application, refresh the job details to update the applied status
              if (state.mode == 'ajiriwa') {
                // Get the current job slug from the JobBloc state
                final currentState = jobBloc.state;
                if (currentState is JobLoaded) {
                  // Reload job details to update the applied status
                  jobBloc
                      .add(LoadJobDetailsEvent(currentState.jobDetails.slug));
                }
              }
            },
            child: Text(context.l10n.ok),
          ),
        ],
      ),
    );
  }
}

/// Runs [onInit] once, when the widget is first inserted into the tree.
class _RunOnce extends StatefulWidget {
  final VoidCallback onInit;
  final Widget child;

  const _RunOnce({required this.onInit, required this.child});

  @override
  State<_RunOnce> createState() => _RunOnceState();
}

class _RunOnceState extends State<_RunOnce> {
  @override
  void initState() {
    super.initState();
    widget.onInit();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Once the job has loaded, starts the same flow the Apply Now button starts. Used when the
/// screen is opened to continue a draft application.
class _StartApplyWhenLoaded extends StatefulWidget {
  final bool enabled;
  final Widget child;

  const _StartApplyWhenLoaded({required this.enabled, required this.child});

  @override
  State<_StartApplyWhenLoaded> createState() => _StartApplyWhenLoadedState();
}

class _StartApplyWhenLoadedState extends State<_StartApplyWhenLoaded> {
  bool _started = false;

  @override
  Widget build(BuildContext context) {
    return BlocListener<JobBloc, JobState>(
      listenWhen: (_, state) =>
          widget.enabled && !_started && state is JobLoaded,
      listener: (context, state) {
        _started = true;
        final job = (state as JobLoaded).jobDetails;
        // A closed job cannot be applied to; the screen shows it as Closed.
        if (job.expired || isDeadlinePassed(job.deadline) || job.id <= 0) return;
        context.read<ApplyBloc>().add(ApplyEligibilityRequested(job.id));
      },
      child: widget.child,
    );
  }
}


/// For a job applied for outside Ajiriwa: a cover letter written for it (the paid writer, through
/// the assistant, with a PDF to attach). Tailoring the CV is the "Optimize CV" button below.
class _PrepareApplicationCard extends StatelessWidget {
  final JobDetails job;

  const _PrepareApplicationCard({required this.job});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(Icons.auto_awesome, size: 20, color: scheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(l10n.prepareApplicationTitle,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
              ),
            ]),
            const SizedBox(height: 6),
            Text(
              job.applyMethod.toLowerCase() == 'url' ? l10n.prepareApplicationBodyUrl : l10n.prepareApplicationBodyInstructions,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 4, children: [
              FilledButton.tonalIcon(
                onPressed: () {
                  ActivityTracker.instance.track('prepare_cover_letter_tapped', props: {'job_id': job.id, 'apply_method': job.applyMethod});
                  AssistantScreen.open(
                    context,
                    location: AppRouter.jobViewPath.replaceFirst(':slug', job.slug),
                    jobTitle: job.title,
                    firstMessage: l10n.writeCoverLetterForThisJob,
                  );
                },
                icon: const Icon(Icons.edit_note_rounded, size: 18),
                label: Text(l10n.writeCoverLetterShort),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}
