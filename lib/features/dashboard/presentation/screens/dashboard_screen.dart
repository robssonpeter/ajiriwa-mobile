import 'package:intl/intl.dart';
import '../../../../core/l10n/locale_controller.dart';
import '../widgets/first_run_checklist.dart';
import '../../../../core/widgets/slow_loading_notice.dart';
import 'package:flutter/material.dart';
import '../../../applications/domain/utils/application_status.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/navigation/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/company_logo.dart';
import '../../../auth/domain/entities/user.dart';
import '../../../auth/presentation/bloc/bloc.dart';
import '../../domain/entities/dashboard.dart';
import '../bloc/bloc.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../auth/domain/entities/user_display.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return context.l10n.greetingMorning;
    if (hour < 17) return context.l10n.greetingAfternoon;
    return context.l10n.greetingEvening;
  }

  @override
  void initState() {
    super.initState();
    // BlocListener only fires on state *changes*. If the user is already
    // authenticated when this screen mounts (e.g. on app launch), the
    // listener never fires. We dispatch here to cover that case.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final authState = context.read<AuthBloc>().state;
      if (authState is Authenticated) {
        context.read<DashboardBloc>().add(LoadDashboardEvent());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      // Only re-trigger when auth state actually transitions to Authenticated
      // (e.g. after a login). initState handles the already-authenticated case.
      listener: (context, authState) {
        // Once a profile switch has finished (loading during it would fetch the old profile).
        if (authState is Authenticated && !authState.switching) {
          context.read<DashboardBloc>().add(LoadDashboardEvent());
        }
      },
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, authState) {
          if (authState is Authenticated && authState.switching) {
            return Scaffold(body: SafeArea(child: _buildSkeleton()));
          }
          if (authState is Authenticated) {
            return Scaffold(
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              body: SafeArea(
                child: BlocBuilder<DashboardBloc, DashboardState>(
                  builder: (context, state) => ContentReveal(
          ready: !(state is DashboardLoading || state is DashboardInitial),
          child: Builder(builder: (context) {
                    if (state is DashboardLoading || state is DashboardInitial) {
                      return SlowLoadingNotice(
                        onRetry: () => context.read<DashboardBloc>().add(LoadDashboardEvent()),
                        child: _buildSkeleton(),
                      );
                    } else if (state is DashboardLoaded) {
                      return _buildContent(context, authState.user, state.dashboard);
                    } else if (state is DashboardError) {
                      return _buildError(context, state.message);
                    }
                    return _buildSkeleton();
                  })),
                ),
              ),
            );
          } else if (authState is AuthLoading) {
            return const Scaffold(body: Center(child: AppLoader()));
          } else {
            Future.microtask(() => context.goNamed(AppRouter.login));
            return const Scaffold(body: Center(child: AppLoader()));
          }
        },
      ),
    );
  }

  // ─────────────────────────────────────────────
  // MAIN CONTENT
  // ─────────────────────────────────────────────

  Widget _buildContent(BuildContext context, User user, Dashboard dashboard) {
    return RefreshIndicator(
      color: AppTheme.primaryColor,
      onRefresh: () async {
        context.read<DashboardBloc>().add(LoadDashboardEvent());
      },
      child: CustomScrollView(
        slivers: [
          // Header
          SliverToBoxAdapter(child: _buildHeader(context, user, dashboard)),

          // Auto-Apply status, so the feature is visible without digging through Profile
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: _buildAutoApplyCard(context, dashboard),
            ),
          ),

          // Recommended jobs
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        context.l10n.recommendedForYou,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      TextButton(
                        onPressed: () => context.goNamed('jobs'),
                        child: Text(context.l10n.seeAll),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _buildJobCards(context, dashboard.recommendedJobs),
                const SizedBox(height: 28),
              ],
            ),
          ),

          // First steps for someone who has not applied yet
          if (dashboard.totalApplicationsCount == 0 && dashboard.openDraftCount == 0)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: FutureBuilder<bool>(
                  future: FirstRunProgress.hasCreatedAlert(),
                  builder: (context, snapshot) => FirstRunChecklist(
                    profileDone: dashboard.profileCompletion.percentage >= 100,
                    alertDone: snapshot.data ?? false,
                    onProfile: () => context.pushNamed(AppRouter.resumeEdit),
                    onAlert: () => context.pushNamed(AppRouter.jobAlerts),
                    onApply: () => context.goNamed(AppRouter.jobs),
                  ),
                ),
              ),
            ),

          // Drafts that can still be finished
          if (dashboard.openDraftCount > 0)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: _buildDraftsNudge(context, dashboard.openDraftCount),
              ),
            ),

          // Recent applications
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        context.l10n.navApplications,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      if (dashboard.totalApplicationsCount > 0) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${dashboard.totalApplicationsCount}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  TextButton(
                    onPressed: () => context.goNamed('applications'),
                    child: Text(context.l10n.viewAll),
                  ),
                ],
              ),
            ),
          ),
          if (dashboard.recentApplications.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: _buildEmptyApplications(context),
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: _buildApplicationItem(
                      context, dashboard.recentApplications[index]),
                ),
                childCount: dashboard.recentApplications.length,
              ),
            ),

          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────
  // HEADER
  // ─────────────────────────────────────────────

  Widget _buildHeader(BuildContext context, User user, Dashboard dashboard) {
    final firstName = user.displayFirstName;
    final hasMultipleProfiles =
        user.candidates != null && user.candidates!.length > 1;
    final pc = dashboard.profileCompletion;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _buildAvatar(user),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getGreeting(),
                      style: TextStyle(
                        fontSize: 13,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      firstName,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
              // Notification bell with unread count
              IconButton(
                tooltip: context.l10n.notifications,
                onPressed: () async {
                  await context.pushNamed(AppRouter.notifications);
                  // Refresh the unread badge after reading some.
                  if (context.mounted) context.read<DashboardBloc>().add(LoadDashboardEvent());
                },
                icon: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Icon(Icons.notifications_none_rounded,
                        size: 26, color: Theme.of(context).colorScheme.onSurfaceVariant),
                    if (dashboard.unreadNotificationsCount > 0)
                      Positioned(
                        top: -4,
                        right: -4,
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          constraints: const BoxConstraints(
                              minWidth: 20, minHeight: 20),
                          child: Text(
                            dashboard.unreadNotificationsCount > 9
                                ? '9+'
                                : '${dashboard.unreadNotificationsCount}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),

          // Profile switcher — compact inline chip, only when multiple profiles
          if (hasMultipleProfiles) ...[
            const SizedBox(height: 10),
            _buildInlineProfileSwitcher(context, user),
          ],

          // Profile completion nudge — single line, only when significantly incomplete
          if (pc.percentage < 70) ...[
            const SizedBox(height: 10),
            _buildCompletionNudge(context, pc),
          ],
        ],
      ),
    );
  }

  Widget _buildInlineProfileSwitcher(BuildContext context, User user) {
    final selected = user.candidates?.firstWhere(
      (c) => c['id'] == user.selectedCandidateId,
      orElse: () => user.candidates!.first,
    );

    return GestureDetector(
      onTap: () => _showProfileSelectionSheet(context, user),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppTheme.primaryColor.withOpacity(0.07),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.primaryColor.withOpacity(0.15)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.person_outline,
                size: 14, color: AppTheme.primaryColor),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                // The title tells the profiles apart (both were "Peter Mgembe").
                user.selectedProfileTitle ?? selected?['label'] ?? context.l10n.defaultCv,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.secondary,
                ),
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.unfold_more,
                size: 14, color: AppTheme.primaryColor),
          ],
        ),
      ),
    );
  }

  Widget _buildCompletionNudge(BuildContext context, ProfileCompletion pc) {
    // 'resume_edit' isn't a route (it is 'resume-edit'), so the tap did nothing. Opaque, so the
    // whole line answers, not only the bar and the words.
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => context.pushNamed(AppRouter.resumeEdit),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              width: 80,
              height: 4,
              child: LinearProgressIndicator(
                value: pc.percentage / 100,
                backgroundColor: Theme.of(context).colorScheme.outlineVariant,
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.orange),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            context.l10n.profileCompleteNudge(pc.percentage),
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildAvatar(User user) {
    final initials = user.displayFullName
        .trim()
        .split(' ')
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0].toUpperCase())
        .join();
    final photo = user.displayPhotoUrl;
    final hasPhoto = photo != null;

    return CircleAvatar(
      radius: 26,
      backgroundColor: AppTheme.primaryDeep,
      // The photo is drawn over the initials, so a photo that fails to load falls back to them.
      foregroundImage: hasPhoto ? NetworkImage(photo) : null,
      onForegroundImageError: hasPhoto ? (_, __) {} : null,
      child: Text(
        initials,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18),
      ),
    );
  }

  void _showProfileSelectionSheet(BuildContext context, User user) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(context.l10n.switchProfile,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: user.candidates!.length,
                  separatorBuilder: (_, __) => const Divider(),
                  itemBuilder: (context, index) {
                    final candidate = user.candidates![index];
                    final isSelected =
                        candidate['id'] == user.selectedCandidateId;
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: isSelected
                            ? AppTheme.primaryColor.withOpacity(0.1)
                            : Theme.of(context).colorScheme.surfaceContainerHighest,
                        child: Icon(Icons.person,
                            color: isSelected
                                ? AppTheme.primaryColor
                                : Theme.of(context).colorScheme.onSurfaceVariant),
                      ),
                      title: Text(
                        candidate['label'] ?? 'CV #${candidate['id']}',
                        style: TextStyle(
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal),
                      ),
                      subtitle: candidate['title'] != null
                          ? Text(candidate['title'])
                          : null,
                      trailing: isSelected
                          ? const Icon(Icons.check_circle,
                              color: AppTheme.primaryColor)
                          : null,
                      onTap: () {
                        Navigator.pop(context);
                        if (!isSelected) {
                          context
                              .read<AuthBloc>()
                              .add(SwitchCandidateEvent(candidate['id']));
                        }
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // RECOMMENDED JOBS
  // ─────────────────────────────────────────────

  Widget _buildJobCards(BuildContext context, List<RecommendedJob> jobs) {
    if (jobs.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Icon(Icons.work_off_outlined,
                  size: 40, color: Theme.of(context).colorScheme.outlineVariant),
              const SizedBox(height: 12),
              Text(
                context.l10n.noRecommendationsTitle,
                style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 4),
              Text(
                context.l10n.noRecommendationsMessage,
                style:
                    TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      );
    }

    return SizedBox(
      height: 184,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        // Settles on a card (card 250 + gap 12); it stopped anywhere, leaving a card cut at the edge.
        physics: const _SnapToCardPhysics(itemExtent: 262),
        itemCount: jobs.length,
        itemBuilder: (context, index) => _buildJobCard(context, jobs[index]),
      ),
    );
  }

  Widget _buildJobCard(BuildContext context, RecommendedJob job) {
    final salary = (job.minSalary != null && job.maxSalary != null)
        ? 'TZS ${_formatSalary(job.minSalary!)}–${_formatSalary(job.maxSalary!)}'
        : null;
    final badge = _jobBadge(job);

    return GestureDetector(
      onTap: () {
        if (job.slug != null) {
          context.pushNamed('job_view', pathParameters: {'slug': job.slug!});
        }
      },
      child: Container(
        width: 250,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _buildCompanyLogo(job.company, size: 38),
                const Spacer(),
                if (badge != null)
                  _buildBadge(badge.label, badge.color),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              job.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 15,
                height: 1.25,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              job.company.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
            const Spacer(),
            Row(
              children: [
                Icon(Icons.location_on_outlined,
                    size: 14, color: Theme.of(context).colorScheme.onSurfaceVariant),
                const SizedBox(width: 3),
                Expanded(
                  child: Text(
                    job.location,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
                  ),
                ),
              ],
            ),
            if (salary != null) ...[
              const SizedBox(height: 4),
              Text(
                salary,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).colorScheme.secondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Returns the most meaningful badge for a job card, in priority order:
  /// Applied > Closing soon (≤5d) > New (posted ≤7d) > null
  _JobBadge? _jobBadge(RecommendedJob job) {
    if (job.isApplied) {
      return _JobBadge(context.l10n.statusApplied, Colors.blue);
    }
    if (job.deadline.isNotEmpty) {
      try {
        final deadline = DateTime.parse(job.deadline);
        final daysLeft = deadline.difference(DateTime.now()).inDays;
        if (daysLeft >= 0 && daysLeft <= 5) {
          final color = daysLeft <= 2 ? Colors.red : Colors.orange;
          final label = daysLeft == 0 ? context.l10n.badgeLastDay : context.l10n.daysLeft(daysLeft);
          return _JobBadge(label, color);
        }
      } catch (_) {}
    }
    if (job.postedAt != null) {
      try {
        final posted = DateTime.parse(job.postedAt!);
        final daysAgo = DateTime.now().difference(posted).inDays;
        if (daysAgo <= 7) return _JobBadge(context.l10n.badgeNew, AppTheme.primaryColor);
      } catch (_) {}
    }
    return null;
  }

  Widget _buildEmptyApplications(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).colorScheme.surfaceContainerHighest),
      ),
      child: Column(
        children: [
          Icon(Icons.send_outlined, size: 36, color: Theme.of(context).colorScheme.outlineVariant),
          const SizedBox(height: 12),
          Text(
            context.l10n.noApplicationsTitle,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            context.l10n.noApplicationsMessage,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  String _formatSalary(int amount) {
    if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1)}M';
    }
    if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(0)}K';
    }
    return amount.toString();
  }

  // ─────────────────────────────────────────────
  // RECENT APPLICATIONS
  // ─────────────────────────────────────────────

  Widget _buildApplicationItem(
      BuildContext context, RecentApplication application) {
    final statusColor = _getStatusColor(application.status);
    final statusText = _getStatusText(application.status);

    return InkWell(
      onTap: () => context.pushNamed(
        AppRouter.applicationView,
        pathParameters: {'id': application.id.toString()},
      ),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        ),
        child: Row(
          children: [
            application.job != null
                ? _buildCompanyLogo(application.job!.company, size: 44)
                : Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.work_outline, color: Theme.of(context).colorScheme.onSurfaceVariant),
                  ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    application.job?.title ?? context.l10n.jobNoLongerAvailable,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 15),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    application.job?.company.name ?? '',
                    style: TextStyle(
                        fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatDate(application.appliedAt),
                    style: TextStyle(
                        fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                statusText,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: statusColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // ERROR STATE
  // ─────────────────────────────────────────────

  Widget _buildError(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.wifi_off_rounded, size: 64, color: Theme.of(context).colorScheme.outlineVariant),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () =>
                  context.read<DashboardBloc>().add(LoadDashboardEvent()),
              icon: const Icon(Icons.refresh_rounded),
              label: Text(context.l10n.tryAgain),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // SKELETON / LOADING
  // ─────────────────────────────────────────────

  Widget _buildSkeleton() {
    return Skeleton(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header skeleton
            Row(
              children: [
                _shimmerBox(width: 48, height: 48, borderRadius: 24),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _shimmerBox(width: 80, height: 12),
                    const SizedBox(height: 6),
                    _shimmerBox(width: 140, height: 20),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 28),
            // Section title
            _shimmerBox(width: 180, height: 18),
            const SizedBox(height: 12),
            // Job cards
            SizedBox(
              height: 196,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 3,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (_, __) =>
                    _shimmerBox(width: 220, height: 196, borderRadius: 16),
              ),
            ),
            const SizedBox(height: 28),
            // Section title
            _shimmerBox(width: 160, height: 18),
            const SizedBox(height: 12),
            // Application items
            ...List.generate(
              3,
              (_) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _shimmerBox(height: 72, borderRadius: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _shimmerBox(
      {double? width, double? height, double borderRadius = 8}) {
    return Container(
      width: width ?? double.infinity,
      height: height ?? 80,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // SHARED HELPERS
  // ─────────────────────────────────────────────

  Widget _buildCompanyLogo(Company company, {double size = 40}) {
    return CompanyLogo(url: company.effectiveLogoUrl, name: company.name, size: size);
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      final diff = DateTime.now().difference(date).inDays;
      if (diff == 0) return context.l10n.today;
      if (diff == 1) return context.l10n.yesterday;
      if (diff < 7) return context.l10n.timeAgoDays(diff);
      if (diff < 30) return context.l10n.timeAgoWeeks((diff / 7).floor());
      return DateFormat.yMMMd(context.l10n.localeName).format(date);
    } catch (_) {
      return dateStr;
    }
  }

  Widget _buildAutoApplyCard(BuildContext context, Dashboard dashboard) {
    final scheme = Theme.of(context).colorScheme;
    final enabled = dashboard.autoApplySettings?.enabled ?? false;
    final l10n = context.l10n;
    final title = enabled ? l10n.autoApplyOnTitle : l10n.autoApplyOffTitle;
    final detail = enabled
        ? (dashboard.autoAppliedCount > 0 ? l10n.autoApplySent(dashboard.autoAppliedCount) : l10n.autoApplyWaiting)
        : l10n.autoApplySetupHint;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => context.pushNamed(AppRouter.autoApply),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.auto_awesome_outlined, color: scheme.secondary, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(detail, style: TextStyle(color: scheme.onSurfaceVariant)),
                  ],
                ),
              ),
              Text(enabled ? l10n.manage : l10n.setUp,
                  style: TextStyle(color: scheme.secondary, fontWeight: FontWeight.w700)),
              Icon(Icons.chevron_right, color: scheme.secondary),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDraftsNudge(BuildContext context, int count) {
    final scheme = Theme.of(context).colorScheme;
    final text = context.l10n.unfinishedCount(count);

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => context.goNamed('applications'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.edit_note_rounded, color: scheme.secondary, size: 28),
              const SizedBox(width: 12),
              Expanded(child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600))),
              const SizedBox(width: 8),
              Text(context.l10n.continueLabel, style: TextStyle(color: scheme.secondary, fontWeight: FontWeight.w700)),
              Icon(Icons.chevron_right, color: scheme.secondary),
            ],
          ),
        ),
      ),
    );
  }

  String _getStatusText(int status) => localizedApplicationStatus(context.l10n, status);

  Color _getStatusColor(int status) =>
      applicationStatusColor(status, Theme.of(context).colorScheme.onSurfaceVariant);
}

class _JobBadge {
  final String label;
  final Color color;
  const _JobBadge(this.label, this.color);
}



/// Horizontal scrolling that comes to rest with a card aligned to the start.
class _SnapToCardPhysics extends ScrollPhysics {
  final double itemExtent;

  const _SnapToCardPhysics({required this.itemExtent, super.parent});

  @override
  _SnapToCardPhysics applyTo(ScrollPhysics? ancestor) =>
      _SnapToCardPhysics(itemExtent: itemExtent, parent: buildParent(ancestor));

  @override
  Simulation? createBallisticSimulation(ScrollMetrics position, double velocity) {
    if ((velocity <= 0 && position.pixels <= position.minScrollExtent) ||
        (velocity >= 0 && position.pixels >= position.maxScrollExtent)) {
      return super.createBallisticSimulation(position, velocity);
    }
    var page = position.pixels / itemExtent;
    if (velocity.abs() > toleranceFor(position).velocity) {
      page = velocity > 0 ? page.floorToDouble() + 1 : page.ceilToDouble() - 1;
    } else {
      page = page.roundToDouble();
    }
    final target = (page * itemExtent).clamp(position.minScrollExtent, position.maxScrollExtent);
    if ((target - position.pixels).abs() < 0.5) return null;
    return ScrollSpringSimulation(spring, position.pixels, target, velocity, tolerance: toleranceFor(position));
  }

  @override
  bool get allowImplicitScrolling => false;
}
