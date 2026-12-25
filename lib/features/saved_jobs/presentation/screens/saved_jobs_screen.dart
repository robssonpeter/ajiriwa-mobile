import '../../../../core/l10n/locale_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../jobs/presentation/bloc/bloc.dart';
import '../../../jobs/presentation/screens/apply_screen.dart';
import '../../presentation/bloc/saved_jobs_bloc.dart';
import '../../presentation/bloc/saved_jobs_event.dart';
import '../../presentation/bloc/saved_jobs_state.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/company_logo.dart';
import '../../../../core/utils/deadline.dart';
import '../../../../core/l10n/closing_text.dart';
import '../../../../core/l10n/job_type.dart';

/// Saved Jobs screen - shows the jobs that the user has saved for later
class SavedJobsScreen extends StatelessWidget {
  /// Constructor
  const SavedJobsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SavedJobsBloc>()..add(LoadSavedJobsEvent()),
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.l10n.savedJobs),
          actions: [
            IconButton(
              icon: const Icon(Icons.search),
              onPressed: () {
                // TODO: Implement search functionality
              },
            ),
          ],
        ),
        body: _buildSavedJobsList(context),
      ),
    );
  }

  Widget _buildSavedJobsList(BuildContext context) {
    return BlocBuilder<SavedJobsBloc, SavedJobsState>(
      builder: (context, state) => ContentReveal(
          ready: !(state is SavedJobsInitial || state is SavedJobsLoading),
          child: Builder(builder: (context) {
        if (state is SavedJobsInitial) {
          // Trigger loading if in initial state
          context.read<SavedJobsBloc>().add(LoadSavedJobsEvent());
          return _buildSkeletonJobsList();
        } else if (state is SavedJobsLoading) {
          return _buildSkeletonJobsList();
        } else if (state is SavedJobsError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  context.l10n.errorWithMessage(state.message),
                  style: TextStyle(color: Colors.red.shade700),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    context.read<SavedJobsBloc>().add(LoadSavedJobsEvent());
                  },
                  child: Text(context.l10n.retry),
                ),
              ],
            ),
          );
        } else if (state is SavedJobsLoaded) {
          final savedJobs = state.savedJobs;

          if (savedJobs.isEmpty) {
            return _buildEmptyState(context);
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: savedJobs.length,
            itemBuilder: (context, index) {
              final job = savedJobs[index];
              return Dismissible(
                key: Key('saved-job-${job.id}'),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20.0),
                  color: Colors.red,
                  child: const Icon(
                    Icons.delete,
                    color: Colors.white,
                  ),
                ),
                onDismissed: (direction) {
                  // Remove job from saved jobs
                  context.read<SavedJobsBloc>().add(RemoveFromSavedJobsEvent(jobId: job.id));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
          // With an action a SnackBar stays until tapped (Flutter 3.32+); it stayed for minutes and blocked taps.
          persist: false,
                      content: Text(context.l10n.jobRemovedFromSaved(job.title)),
                      action: SnackBarAction(
                        label: context.l10n.undo,
                        onPressed: () {
                          // Reload saved jobs for now
                          context.read<SavedJobsBloc>().add(LoadSavedJobsEvent());
                        },
                      ),
                    ),
                  );
                },
                child: Card(
                  margin: const EdgeInsets.only(bottom: 16.0),
                  child: InkWell(
                    onTap: () {
                      // Navigate to job details screen
                      if (job.slug.isNotEmpty) {
                        context.pushNamed(
                          AppRouter.jobView,
                          pathParameters: {'slug': job.slug},
                        );
                      } else {
                        // Show error message if slug is not available
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(context.l10n.jobDetailsUnavailable),
                          ),
                        );
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              // The same logo as the Jobs list (a generic building icon before).
                              CompanyLogo(url: job.company.logoUrl, name: job.company.name, size: 40),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      job.title,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    Text(
                                      job.company.name,
                                      style: TextStyle(
                                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.bookmark),
                                color: Theme.of(context).colorScheme.primary,
                                onPressed: () {
                                  // Remove job from saved jobs
                                  context.read<SavedJobsBloc>().add(RemoveFromSavedJobsEvent(jobId: job.id));
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
          // With an action a SnackBar stays until tapped (Flutter 3.32+); it stayed for minutes and blocked taps.
          persist: false,
                                      content: Text(context.l10n.jobRemovedFromSaved(job.title)),
                                      action: SnackBarAction(
                                        label: context.l10n.undo,
                                        onPressed: () {
                                          // Reload saved jobs for now
                                          context.read<SavedJobsBloc>().add(LoadSavedJobsEvent());
                                        },
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              _buildJobDetail(context, Icons.location_on, job.location),
                              const SizedBox(width: 16),
                              _buildJobDetail(context, Icons.work, localizedJobType(context.l10n, job.type.name)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          // Like the Jobs list: when it closes, and the salary only when there is one (it said
                          // "Salary not specified", or dollars).
                          Wrap(
                            spacing: 16,
                            runSpacing: 6,
                            children: [
                              if (closingInfo(job.deadline) case final closing?)
                                _buildJobDetail(
                                  context,
                                  Icons.event_outlined,
                                  localizedClosing(context.l10n, closing, Localizations.localeOf(context).languageCode),
                                ),
                              if (job.minSalary != null && job.maxSalary != null)
                                _buildJobDetail(context, Icons.payments_outlined, 'TZS ${job.minSalary} – ${job.maxSalary}'),
                              if (job.timeAgo.isNotEmpty) _buildJobDetail(context, Icons.access_time, job.timeAgo),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () {
                                    // Navigate to job details screen
                                    if (job.slug.isNotEmpty) {
                                      context.pushNamed(
                                        AppRouter.jobView,
                                        pathParameters: {'slug': job.slug},
                                      );
                                    } else {
                                      // Show error message if slug is not available
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(context.l10n.jobDetailsUnavailable),
                                        ),
                                      );
                                    }
                                  },
                                  child: Text(context.l10n.viewDetails),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () {
                                    // Navigate to apply screen
                                    if (job.slug.isNotEmpty) {
                                      // Create an instance of ApplyBloc
                                      final applyBloc = sl<ApplyBloc>();

                                      // Navigate to the Apply screen
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (context) => BlocProvider.value(
                                            value: applyBloc,
                                            child: ApplyScreen(
                                              slug: job.slug,
                                              applicationMethod: 'ajiriwa',
                                              screening: null, // No screening questions initially
                                            ),
                                          ),
                                        ),
                                      );
                                    } else {
                                      // Show error message if slug is not available
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(context.l10n.jobDetailsUnavailable),
                                        ),
                                      );
                                    }
                                  },
                                  child: Text(context.l10n.applyNow),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        }

        // Fallback - use skeleton loader for any other state
        return _buildSkeletonJobsList();
      })),
    );
  }

  Widget _buildJobDetail(BuildContext context, IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: Theme.of(context).colorScheme.onSurfaceVariant),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return EmptyState(
      icon: Icons.bookmark_border,
      title: context.l10n.noSavedTitle,
      message: context.l10n.noSavedMessage,
      actionLabel: context.l10n.browseJobs,
      onAction: () => context.goNamed(AppRouter.jobs),
    );
  }

  /// Build a skeleton loading UI for saved jobs list
  Widget _buildSkeletonJobsList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      physics: const NeverScrollableScrollPhysics(), // Disable scrolling
      shrinkWrap: true, // Ensure the ListView takes only the space it needs
      itemCount: 5, // Show 5 skeleton cards
      itemBuilder: (context, index) => _buildSkeletonJobCard(context),
    );
  }

  /// Build a skeleton loading UI for a single job card
  Widget _buildSkeletonJobCard(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16.0),
      child: Container(
        width: double.infinity,
        height: 210, // Adjusted height for job card
        child: Skeleton(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Company logo and title row
                Row(
                  children: [
                    // Logo placeholder
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                    ),
                    const SizedBox(width: 16),

                    // Title and company placeholders
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: double.infinity,
                            height: 16,
                            color: Theme.of(context).colorScheme.surface,
                          ),
                          const SizedBox(height: 8),
                          Container(
                            width: 150,
                            height: 12,
                            color: Theme.of(context).colorScheme.surface,
                          ),
                        ],
                      ),
                    ),

                    // Bookmark icon placeholder
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Location placeholder
                Row(
                  children: [
                    Container(
                      width: 120,
                      height: 12,
                      color: Theme.of(context).colorScheme.surface,
                    ),
                    const SizedBox(width: 16),
                    Container(
                      width: 100,
                      height: 12,
                      color: Theme.of(context).colorScheme.surface,
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Job type and time row placeholder
                Row(
                  children: [
                    Container(
                      width: 80,
                      height: 12,
                      color: Theme.of(context).colorScheme.surface,
                    ),
                    const SizedBox(width: 16),
                    Container(
                      width: 100,
                      height: 12,
                      color: Theme.of(context).colorScheme.surface,
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Buttons placeholder
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 36,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(4.0),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Container(
                        height: 36,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(4.0),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
