import '../../../../core/l10n/time_ago.dart';
import '../../../../core/l10n/locale_controller.dart';
import '../../../../core/widgets/slow_loading_notice.dart';
import 'package:flutter/material.dart';
import '../../domain/utils/application_status.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection_container.dart';
import '../bloc/applications_bloc.dart';
import '../bloc/applications_event.dart';
import '../bloc/applications_state.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/company_logo.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../domain/entities/application.dart';
import '../../domain/utils/application_filter.dart';
import '../../../../core/widgets/app_loader.dart';

/// Applications screen - shows the user's job applications and their statuses
/// Whether the All tab shows its drafts for closed jobs (folded by default; kept for the session).
final ValueNotifier<bool> _closedDraftsOpen = ValueNotifier<bool>(false);

class _ClosedDraftsToggle {
  final int count;
  const _ClosedDraftsToggle(this.count);
}

class ApplicationsScreen extends StatelessWidget {
  /// Constructor
  const ApplicationsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ApplicationsBloc>()..add(const LoadApplicationsEvent()),
      child: DefaultTabController(
        length: 3,
        child: Scaffold(
          appBar: AppBar(
            title: Text(context.l10n.myApplications),
            bottom: TabBar(
              tabs: [
                Tab(text: context.l10n.tabAll),
                Tab(text: context.l10n.tabSubmitted),
                Tab(text: context.l10n.tabDrafts),
              ],
            ),
          ),
          body: TabBarView(
            children: [
              _buildApplicationsList(context, 'all'),
              _buildApplicationsList(context, 'active'),
              _buildApplicationsList(context, 'archived'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildApplicationsList(BuildContext context, String filter) {
    return ValueListenableBuilder<bool>(
      valueListenable: _closedDraftsOpen,
      builder: (context, _, __) => _buildApplicationsListBody(context, filter),
    );
  }

  Widget _buildApplicationsListBody(BuildContext context, String filter) {
    return BlocBuilder<ApplicationsBloc, ApplicationsState>(
      builder: (context, state) => ContentReveal(
          ready: !(state is ApplicationsInitial || state is ApplicationsLoading),
          child: Builder(builder: (context) {
        if (state is ApplicationsInitial) {
          // Trigger loading if in initial state
          context.read<ApplicationsBloc>().add(const LoadApplicationsEvent());
          return SlowLoadingNotice(
            onRetry: () => context.read<ApplicationsBloc>().add(const LoadApplicationsEvent()),
            child: _buildSkeletonApplicationsList(),
          );
        } else if (state is ApplicationsLoading) {
          return SlowLoadingNotice(
            onRetry: () => context.read<ApplicationsBloc>().add(const LoadApplicationsEvent()),
            child: _buildSkeletonApplicationsList(),
          );
        } else if (state is ApplicationsError) {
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
                    context.read<ApplicationsBloc>().add(const LoadApplicationsEvent());
                  },
                  child: Text(context.l10n.retry),
                ),
              ],
            ),
          );
        } else if (state is ApplicationsLoaded || state is ApplicationsLoadingMore) {
          final applications = state is ApplicationsLoaded
              ? state.applications
              : (state as ApplicationsLoadingMore).applications;

          // Filter applications based on the selected tab
          final filteredApplications = ApplicationFilter.apply(applications, filter);
          final hasMore = state.hasMore;
          final loadingMore = state is ApplicationsLoadingMore;

          // A tab only filters the pages loaded so far: keep fetching until it has something to show.
          if (ApplicationFilter.needsMorePages(
            filter: filter,
            visibleInTab: filteredApplications.length,
            hasMore: hasMore,
            loadingMore: loadingMore,
          )) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (context.mounted) context.read<ApplicationsBloc>().add(LoadMoreApplicationsEvent());
            });
          }

          if (filteredApplications.isEmpty) {
            // Still looking through later pages: show that, not "nothing here".
            if (hasMore || loadingMore) return _buildSkeletonApplicationsList();
            return _buildEmptyState(context, filter);
          }

          // The All tab leads with drafts that can still be finished, then submitted
          // applications, then drafts for jobs that have closed.
          final rows = <Object>[];
          if (filter == 'all') {
            final groups = GroupedApplications.from(filteredApplications);
            if (groups.unfinished.isNotEmpty) {
              rows..add(context.l10n.sectionUnfinished(groups.unfinished.length))..addAll(groups.unfinished);
            }
            if (groups.submitted.isNotEmpty) {
              if (groups.unfinished.isNotEmpty) rows.add(context.l10n.sectionSubmitted);
              rows.addAll(groups.submitted);
            }
            if (groups.closedDrafts.isNotEmpty) {
              // Folded by default: dozens of drafts for closed jobs buried the list.
              rows.add(_ClosedDraftsToggle(groups.closedDrafts.length));
              if (_closedDraftsOpen.value) rows.addAll(groups.closedDrafts);
            }
          } else {
            rows.addAll(filteredApplications);
          }

          return Stack(
            children: [
              // Applications list
              NotificationListener<ScrollNotification>(
                onNotification: (ScrollNotification scrollInfo) {
                  if (scrollInfo is ScrollEndNotification &&
                      scrollInfo.metrics.pixels >= scrollInfo.metrics.maxScrollExtent * 0.9 &&
                      state.hasMore &&
                      state is! ApplicationsLoadingMore) {
                    // Load more applications when user scrolls to 90% of the list
                    context.read<ApplicationsBloc>().add(LoadMoreApplicationsEvent());
                  }
                  return false;
                },
                child: ListView.builder(
                  padding: const EdgeInsets.all(16.0),
                  itemCount: rows.length + (state.hasMore ? 1 : 0),
                  itemBuilder: (context, index) {
                    // Show loading indicator at the bottom when loading more
                    if (index == rows.length) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(16.0),
                          child: AppLoader(),
                        ),
                      );
                    }

                    final row = rows[index];
                    if (row is String) return _buildSectionHeader(context, row);
                    if (row is _ClosedDraftsToggle) return _buildClosedDraftsToggle(context, row.count);
                    return _buildApplicationCard(context, row as Application);
                  },
                ),
              ),
              // Show loading overlay when loading more
              if (state is ApplicationsLoadingMore) ...[
                const Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: LinearProgressIndicator(),
                ),
              ]
            ],
          );
        }

        // Fallback
        return const Center(child: AppLoader());
      })),
    );
  }

  Widget _buildClosedDraftsToggle(BuildContext context, int count) {
    final open = _closedDraftsOpen.value;
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => _closedDraftsOpen.value = !open,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 8, 4, 12),
        child: Row(children: [
          Expanded(
            child: Text(
              context.l10n.sectionClosedDraftsCount(count),
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: color),
            ),
          ),
          Icon(open ? Icons.expand_less : Icons.expand_more, color: color),
        ]),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 12),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w800,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  Widget _buildApplicationCard(BuildContext context, Application application) {
    final isDraft = application.isDraft;
    final canContinue = isDraft && application.canStillApply() && (application.jobSlug?.isNotEmpty ?? false);
    final closing = formatClosingDay(application.deadline, languageCode: Localizations.localeOf(context).languageCode);
    final l10n = context.l10n;
    final saved = localizeTimeAgo(l10n, application.timeAgo);
    final when = isDraft
        ? (!application.canStillApply()
            ? l10n.closedDraftSaved(saved)
            : closing != null
                ? l10n.closesDraftSaved(closing, saved)
                : l10n.draftSaved(saved))
        : l10n.appliedWhen(saved, application.appliedOn);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () async {
          final bloc = context.read<ApplicationsBloc>();
          final withdrawn = await context.pushNamed<bool>(
            AppRouter.applicationView,
            pathParameters: {'id': application.applicationId.toString()},
          );
          // A withdrawn application is gone from the server: drop it from the list too
          if (withdrawn == true) bloc.add(const LoadApplicationsEvent());
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CompanyLogo(url: application.companyLogoUrl, name: application.companyName, size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      // The advert was removed: say so rather than show a card with no title.
                      application.jobTitle.trim().isEmpty ? context.l10n.jobNoLongerAvailable : application.jobTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, height: 1.25),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      application.companyName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        _buildStatusChip(context, application.applicationStatus),
                        if (application.autoApplied) ...[
                          const SizedBox(width: 6),
                          _buildAutoTag(context),
                        ],
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            when,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                    if (canContinue) ...[
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 40,
                        child: ElevatedButton(
                          onPressed: () => context.push('/job/${application.jobSlug}?apply=1'),
                          style: ElevatedButton.styleFrom(minimumSize: const Size(0, 40)),
                          child: Text(context.l10n.continueApplication),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Theme.of(context).colorScheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }

  /// Marks applications Auto-Apply sent, so people can tell them from their own.
  Widget _buildAutoTag(BuildContext context) {
    final color = Theme.of(context).colorScheme.secondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: color.withValues(alpha: 0.5)),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(context.l10n.autoTag, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700)),
    );
  }

  /// A soft tinted chip: coloured text on a pale background.
  Widget _buildStatusChip(BuildContext context, String status) {
    final Color color;
    switch (status) {
      case 'Drafted':
        color = Theme.of(context).colorScheme.onSurfaceVariant;
        break;
      case 'Applied':
        color = Colors.blue.shade700;
        break;
      case 'Rejected':
        color = Colors.red.shade700;
        break;
      case 'Shortlisted':
        color = Colors.amber.shade800;
        break;
      case 'To be interviewed':
        color = Colors.purple.shade600;
        break;
      case 'Interviewed':
        color = Colors.deepPurple.shade600;
        break;
      case 'Selected':
        color = Theme.of(context).colorScheme.secondary;
        break;
      default:
        color = Theme.of(context).colorScheme.onSurfaceVariant;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        localizedApplicationStatusName(context.l10n, status),
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, String filter) {
    switch (filter) {
      case 'active':
        return EmptyState(
          icon: Icons.send_outlined,
          title: context.l10n.emptySubmittedTitle,
          message: context.l10n.emptySubmittedMessage,
          actionLabel: context.l10n.browseJobs,
          onAction: () => context.goNamed(AppRouter.jobs),
        );
      case 'archived':
        return EmptyState(
          icon: Icons.edit_note,
          title: context.l10n.emptyDraftsTitle,
          message: context.l10n.emptyDraftsMessage,
        );
      default:
        return EmptyState(
          icon: Icons.description_outlined,
          title: context.l10n.emptyApplicationsTitle,
          message: context.l10n.emptyApplicationsMessage,
          actionLabel: context.l10n.browseJobs,
          onAction: () => context.goNamed(AppRouter.jobs),
        );
    }
  }

  /// Build a skeleton loading UI for applications list
  Widget _buildSkeletonApplicationsList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      physics: const NeverScrollableScrollPhysics(), // Disable scrolling
      shrinkWrap: true, // Ensure the ListView takes only the space it needs
      itemCount: 5, // Show 5 skeleton cards
      itemBuilder: (context, index) => _buildSkeletonApplicationCard(context),
    );
  }

  /// Build a skeleton loading UI for a single application card
  Widget _buildSkeletonApplicationCard(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16.0),
      child: Container(
        width: double.infinity,
        height: 150, // Adjusted height for application card
        child: Skeleton(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Job title and status row
                Row(
                  children: [
                    // Title placeholder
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
                    // Status chip placeholder
                    Container(
                      width: 80,
                      height: 24,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Applied date placeholder
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        height: 12,
                        color: Theme.of(context).colorScheme.surface,
                      ),
                    ),
                    const SizedBox(width: 8),
                    // View details button placeholder
                    Container(
                      width: 100,
                      height: 24,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(4),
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
