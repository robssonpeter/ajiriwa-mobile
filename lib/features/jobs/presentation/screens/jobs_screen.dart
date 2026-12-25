import 'dart:async';
import '../../../../core/widgets/sign_in_required.dart';
import '../../../../core/l10n/time_ago.dart';
import '../../../../core/l10n/closing_text.dart';
import '../../../../core/l10n/locale_controller.dart';
import '../../../../core/widgets/slow_loading_notice.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/deadline.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/navigation/app_router.dart';
import '../../../../core/widgets/company_logo.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../domain/entities/job_listing.dart';
import '../bloc/bloc.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/job_type.dart';
import '../../../../core/analytics/activity_tracker.dart';

/// Jobs screen - allows users to browse and search for jobs
class JobsScreen extends StatefulWidget {
  /// Constructor
  const JobsScreen({Key? key}) : super(key: key);

  @override
  State<JobsScreen> createState() => _JobsScreenState();
}

class _JobsScreenState extends State<JobsScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;
  final ScrollController _scrollController = ScrollController();
  bool _showFilters = false;

  // Filter values
  String? _location;
  String? _jobType;
  int? _category;
  int? _industry;
  int? _minSalary;
  int? _maxSalary;

  @override
  void initState() {
    super.initState();

    // Load jobs when the screen is first built
    context.read<JobsBloc>().add(const LoadJobsEvent());

    // Add scroll listener for infinite scrolling
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    // Check if we've reached the bottom of the list
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      // Get the current state
      final state = context.read<JobsBloc>().state;

      // Only load more if we're in a loaded state and not already loading
      if (state is JobsLoaded && !(context.read<JobsBloc>().state is JobsLoading)) {
        context.read<JobsBloc>().add(LoadMoreJobsEvent());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.browseJobsTitle),
        actions: [
          if (isSignedIn(context))
            IconButton(
              icon: const Icon(Icons.notifications_none),
              tooltip: context.l10n.jobAlertsTooltip,
              onPressed: _openJobAlerts,
            ),
          IconButton(
            icon: Icon(
              _showFilters ? Icons.filter_list_off : Icons.filter_list,
            ),
            onPressed: () {
              setState(() {
                _showFilters = !_showFilters;
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: context.l10n.searchJobsHint,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _searchController,
                  builder: (context, value, _) => value.text.isEmpty
                      ? const SizedBox.shrink()
                      : IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchDebounce?.cancel();
                            _searchController.clear();
                            _applyCurrentFilters(); // back to the full list (it kept the old results)
                          },
                        ),
                ),
              ),
              textInputAction: TextInputAction.search,
              // Searches as you type (after a short pause) and keeps the filters; it only searched
              // on Enter, and Enter dropped the filters.
              onChanged: (_) {
                _searchDebounce?.cancel();
                _searchDebounce = Timer(const Duration(milliseconds: 500), () {
                  if (mounted) _applyCurrentFilters();
                });
              },
              onSubmitted: (_) {
                _searchDebounce?.cancel();
                _applyCurrentFilters();
              },
            ),
          ),

          // With nothing typed, the list is ordered by how well jobs fit the profile.
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _searchController,
            builder: (context, value, _) => value.text.trim().isNotEmpty || !isSignedIn(context)
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 16, 8),
                    child: Row(
                      children: [
                        Icon(Icons.auto_awesome, size: 14, color: Theme.of(context).colorScheme.secondary),
                        const SizedBox(width: 6),
                        Text(
                          context.l10n.sortedForYou,
                          style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
          ),

          // After a search, the natural next step: be told when more of these appear.
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _searchController,
            builder: (context, value, _) => value.text.trim().isEmpty || !isSignedIn(context)
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: _openJobAlerts,
                        icon: const Icon(Icons.notifications_active_outlined, size: 18),
                        label: Text(context.l10n.alertMeToJobs),
                      ),
                    ),
                  ),
          ),

          // Filters section
          if (_showFilters)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Filters',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8.0,
                    runSpacing: 8.0,
                    children: [
                      _buildFilterChip('Category', Icons.category),
                      _buildFilterChip('Type', Icons.work),
                      _buildFilterChip('Location', Icons.location_on),
                      _buildFilterChip('Salary', Icons.attach_money),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            // Clear all filters
                            setState(() {
                              _location = null;
                              _jobType = null;
                              _category = null;
                              _industry = null;
                              _minSalary = null;
                              _maxSalary = null;
                            });

                            // Reload jobs without filters
                            context.read<JobsBloc>().add(ClearFiltersEvent());
                          },
                          child: Text(context.l10n.clear),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            // Apply filters
                            context.read<JobsBloc>().add(ApplyFiltersEvent(
                              query: _searchController.text.isNotEmpty ? _searchController.text : null,
                              location: _location,
                              jobType: _jobType,
                              category: _category,
                              industry: _industry,
                              minSalary: _minSalary,
                              maxSalary: _maxSalary,
                            ));
                          },
                          child: Text(context.l10n.apply),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),

          // Active filters display
          BlocBuilder<JobsBloc, JobsState>(
            builder: (context, state) {
              if (state is JobsLoaded && state.filters.isNotEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Active Filters',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8.0,
                        runSpacing: 8.0,
                        children: _buildActiveFilterChips(context, state.filters),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                );
              }
              return const SizedBox.shrink(); // No filters active
            },
          ),

          // Jobs list
          Expanded(
            child: BlocConsumer<JobsBloc, JobsState>(
              listener: (context, state) {
                // Show error message when job save/unsave fails
                if (state is JobSaveErrorState) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
          // With an action a SnackBar stays until tapped (Flutter 3.32+); it stayed for minutes and blocked taps.
          persist: false,
                      content: Text(state.wasSaving
                          ? context.l10n.errorSavingJob(state.message)
                          : context.l10n.errorUnsavingJob(state.message)),
                      action: SnackBarAction(
                        label: context.l10n.retry,
                        onPressed: () {
                          // Retry the operation
                          context.read<JobsBloc>().add(
                                ToggleJobSavedEvent(
                                  jobId: state.jobId,
                                  isSaved: !state.wasSaving,
                                ),
                              );
                        },
                      ),
                    ),
                  );
                }

                // Show success message when job is saved
                else if (state is JobSavedSuccessState) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
          // With an action a SnackBar stays until tapped (Flutter 3.32+); it stayed for minutes and blocked taps.
          persist: false,
                      content: Text(context.l10n.jobAddedToSaved(state.jobTitle)),
                      backgroundColor: Colors.green,
                      action: SnackBarAction(
                        label: context.l10n.viewSaved,
                        textColor: Colors.white,
                        onPressed: () {
                          // Navigate to saved jobs screen
                          context.pushNamed(AppRouter.savedJobs);
                        },
                      ),
                    ),
                  );
                }

                // Show success message when job is unsaved
                else if (state is JobUnsavedSuccessState) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
          // With an action a SnackBar stays until tapped (Flutter 3.32+); it stayed for minutes and blocked taps.
          persist: false,
                      content: Text(context.l10n.jobRemovedFromSaved(state.jobTitle)),
                      action: SnackBarAction(
                        label: context.l10n.undo,
                        onPressed: () {
                          // Undo the unsave operation
                          context.read<JobsBloc>().add(
                                ToggleJobSavedEvent(
                                  jobId: state.jobId,
                                  isSaved: false, // It was just unsaved, so now we want to save it
                                ),
                              );
                        },
                      ),
                    ),
                  );
                }
              },
              builder: (context, state) => ContentReveal(
          ready: !(state is JobsInitial || (state is JobsLoading && state.isInitialLoad)),
          child: Builder(builder: (context) {
                if (state is JobsInitial || (state is JobsLoading && state.isInitialLoad)) {
                  // Show skeleton loading indicators for initial load
                  return SlowLoadingNotice(
                    onRetry: () => context.read<JobsBloc>().add(const LoadJobsEvent()),
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16.0),
                      physics: const NeverScrollableScrollPhysics(), // Disable scrolling
                      shrinkWrap: true, // Ensure the ListView takes only the space it needs
                      itemCount: 5, // Show 5 skeleton cards
                      itemBuilder: (context, index) => _buildSkeletonJobCard(),
                    ),
                  );
                } else if (state is JobsLoadingMore) {
                  // Show current jobs list with skeleton loader at the bottom
                  return _buildJobsList(state, isLoadingMore: true);
                } else if (state is JobsLoaded) {
                  // Show jobs list - for saving/unsaving states, we'll handle the loading UI in the bookmark icon
                  // This ensures we don't show a full-screen loading indicator when saving/unsaving a job
                  if (state.fromCache) {
                    return Column(
                      children: [
                        OfflineBanner(
                          message: context.l10n.offlineJobs,
                          onRetry: () => context.read<JobsBloc>().add(const LoadJobsEvent()),
                        ),
                        Expanded(child: _buildJobsList(state)),
                      ],
                    );
                  }
                  return _buildJobsList(state);
                } else if (state is JobsError) {
                  return EmptyState(
                    icon: Icons.cloud_off_outlined,
                    title: context.l10n.couldntLoadJobs,
                    message: context.l10n.checkConnection,
                    actionLabel: context.l10n.tryAgain,
                    onAction: () => context.read<JobsBloc>().add(const LoadJobsEvent()),
                  );
                } else {
                  // Fallback
                  return const Center(
                    child: AppLoader(),
                  );
                }
              })),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJobsList(JobsLoaded state, {bool isLoadingMore = false}) {
    // Sponsored jobs only on the plain list: pinned above a search or filter result they ignored
    // what the person asked for (the server leaves them out too).
    final narrowed = state.filters.values.any((v) => v != null && '$v'.isNotEmpty);
    final sponsoredJobs = narrowed ? const <JobListing>[] : state.sponsoredJobs;
    final allJobs = [...sponsoredJobs, ...state.jobs];

    if (allJobs.isEmpty) {
      return EmptyState(
        icon: Icons.search_off_rounded,
        title: context.l10n.noJobsFound,
        message: narrowed ? context.l10n.noJobsMatchHint : null,
        actionLabel: narrowed ? context.l10n.clearAll : null,
        onAction: narrowed ? _clearAllFilters : null,
      );
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16.0),
      itemCount: allJobs.length + (isLoadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        // Show skeleton loader at the bottom when loading more
        if (isLoadingMore && index == allJobs.length) {
          return Container(
            height: 200, // Fixed height for the skeleton loader
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: _buildSkeletonJobCard(),
          );
        }

        // Get the job at this index
        final job = allJobs[index];

        // Check if this is a sponsored job
        final isSponsored = index < sponsoredJobs.length;

        // Build the job card
        return _buildJobCard(job, isSponsored);
      },
    );
  }

  void _openJob(JobListing job) {
    if (job.slug.isNotEmpty) {
      context.pushNamed(
        AppRouter.jobView,
        pathParameters: {'slug': job.slug},
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.jobDetailsUnavailable)),
      );
    }
  }

  Widget _buildJobCard(JobListing job, bool isSponsored) {
    final primary = Theme.of(context).colorScheme.primary;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: BorderSide(
        color: isSponsored ? primary.withValues(alpha: 0.6) : Theme.of(context).colorScheme.outlineVariant,
        width: isSponsored ? 1.5 : 1,
      ),
    );

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openJob(job),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isSponsored)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.star_rounded, size: 16, color: primary),
                      const SizedBox(width: 4),
                      Text(
                        context.l10n.sponsored,
                        style: TextStyle(color: Theme.of(context).colorScheme.secondary, fontWeight: FontWeight.w700, fontSize: 12),
                      ),
                    ],
                  ),
                ),

              // Logo, title, company and bookmark
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CompanyLogo(url: job.companyLogoUrl, name: job.companyName, size: 48),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          job.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, height: 1.25),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          job.companyName ?? 'Unknown Company',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                  BlocBuilder<JobsBloc, JobsState>(
                    builder: (context, state) {
                      final isLoading = (state is JobSavingState && state.jobId == job.id) ||
                          (state is JobUnsavingState && state.jobId == job.id);

                      if (isLoading) {
                        return Skeleton(
                          child: IconButton(
                            visualDensity: VisualDensity.compact,
                            icon: Icon(
                              job.isSaved ? Icons.bookmark : Icons.bookmark_border,
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                            onPressed: null,
                          ),
                        );
                      }
                      return IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: job.isSaved ? context.l10n.removeFromSaved : context.l10n.saveJob,
                        icon: Icon(
                          job.isSaved ? Icons.bookmark : Icons.bookmark_border,
                          color: job.isSaved ? primary : Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        onPressed: () {
                          if (!isSignedIn(context)) {
                            showSignInRequired(context);
                            return;
                          }
                          context.read<JobsBloc>().add(
                                ToggleJobSavedEvent(jobId: job.id, isSaved: job.isSaved),
                              );
                        },
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Location, type and age
              Wrap(
                spacing: 16,
                runSpacing: 6,
                children: [
                  if (job.location.isNotEmpty) _buildJobDetail(Icons.location_on_outlined, job.location),
                  if (job.jobType.isNotEmpty) _buildJobDetail(Icons.work_outline, localizedJobType(context.l10n, job.jobType)),
                  if (job.postedTimeago.isNotEmpty) _buildJobDetail(Icons.schedule, localizeTimeAgo(context.l10n, job.postedTimeago)),
                  if (closingInfo(job.deadline) case final closing?)
                    _buildJobDetail(
                      Icons.event_outlined,
                      localizedClosing(context.l10n, closing, Localizations.localeOf(context).languageCode),
                      color: closing.urgent ? AppTheme.dangerText : null,
                    ),
                  if (job.isApplied)
                    _buildJobDetail(Icons.check_circle_outline, context.l10n.statusApplied, color: Colors.green.shade700),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, IconData icon) {
    return FilterChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16),
          const SizedBox(width: 4),
          Text(label),
        ],
      ),
      onSelected: (selected) {
        // Show filter dialog based on the label
        if (label == 'Location') {
          _showLocationFilterDialog();
        } else if (label == 'Type') {
          _showJobTypeFilterDialog();
        } else if (label == 'Category') {
          _showCategoryFilterDialog();
        } else if (label == 'Salary') {
          _showSalaryFilterDialog();
        }
      },
    );
  }

  /// Build active filter chips based on the current filters
  List<Widget> _buildActiveFilterChips(BuildContext context, Map<String, dynamic> filters) {
    final List<Widget> chips = [];

    // Add query filter chip
    if (filters.containsKey('query') && filters['query'] != null) {
      chips.add(
        Chip(
          label: Text(context.l10n.filterSearch('${filters['query']}')),
          deleteIcon: const Icon(Icons.close, size: 16),
          onDeleted: () {
            setState(() {
              _searchController.clear();
            });
            _applyCurrentFilters(excludeFilter: 'query');
          },
        ),
      );
    }

    // Add location filter chip
    if (filters.containsKey('location') && filters['location'] != null) {
      chips.add(
        Chip(
          label: Text(context.l10n.filterLocation('${filters['location']}')),
          deleteIcon: const Icon(Icons.close, size: 16),
          onDeleted: () {
            setState(() {
              _location = null;
            });
            _applyCurrentFilters(excludeFilter: 'location');
          },
        ),
      );
    }

    // Add job type filter chip
    if (filters.containsKey('job_type') && filters['job_type'] != null) {
      chips.add(
        Chip(
          label: Text(context.l10n.filterType('${filters['job_type']}')),
          deleteIcon: const Icon(Icons.close, size: 16),
          onDeleted: () {
            setState(() {
              _jobType = null;
            });
            _applyCurrentFilters(excludeFilter: 'job_type');
          },
        ),
      );
    }

    // Add category filter chip
    if (filters.containsKey('category') && filters['category'] != null) {
      chips.add(
        Chip(
          label: Text(context.l10n.filterCategory(
              _categories?[int.tryParse('${filters['category']}')] ?? '${filters['category']}')),
          deleteIcon: const Icon(Icons.close, size: 16),
          onDeleted: () {
            setState(() {
              _category = null;
            });
            _applyCurrentFilters(excludeFilter: 'category');
          },
        ),
      );
    }

    // Add industry filter chip
    if (filters.containsKey('industry') && filters['industry'] != null) {
      chips.add(
        Chip(
          label: Text(context.l10n.filterIndustry('${filters['industry']}')),
          deleteIcon: const Icon(Icons.close, size: 16),
          onDeleted: () {
            setState(() {
              _industry = null;
            });
            _applyCurrentFilters(excludeFilter: 'industry');
          },
        ),
      );
    }

    // Add salary range filter chip
    if ((filters.containsKey('min_salary') && filters['min_salary'] != null) || 
        (filters.containsKey('max_salary') && filters['max_salary'] != null)) {
      final minSalary = filters['min_salary'];
      final maxSalary = filters['max_salary'];
      String salaryText = '';

      if (minSalary != null && maxSalary != null) {
        salaryText = '$minSalary - $maxSalary';
      } else if (minSalary != null) {
        salaryText = context.l10n.salaryMin('$minSalary');
      } else if (maxSalary != null) {
        salaryText = context.l10n.salaryMax('$maxSalary');
      }

      chips.add(
        Chip(
          label: Text(context.l10n.filterSalary(salaryText)),
          deleteIcon: const Icon(Icons.close, size: 16),
          onDeleted: () {
            setState(() {
              _minSalary = null;
              _maxSalary = null;
            });
            _applyCurrentFilters(excludeFilter: 'salary');
          },
        ),
      );
    }

    // Add "Clear All" chip if there are any filters
    if (chips.isNotEmpty) {
      chips.add(
        ActionChip(
          label: Text(context.l10n.clearAll),
          avatar: const Icon(Icons.clear_all, size: 16),
          onPressed: _clearAllFilters,
        ),
      );
    }

    return chips;
  }

  void _clearAllFilters() {
    _searchDebounce?.cancel();
    setState(() {
      _searchController.clear();
      _location = null;
      _jobType = null;
      _category = null;
      _industry = null;
      _minSalary = null;
      _maxSalary = null;
    });
    context.read<JobsBloc>().add(ClearFiltersEvent());
  }

  /// Apply current filters excluding the specified filter
  void _applyCurrentFilters({String? excludeFilter}) {
    final query = _searchController.text.trim();
    ActivityTracker.instance.track('job_search', props: {
      if (query.isNotEmpty) 'query': query.length > 100 ? query.substring(0, 100) : query,
      'category': _category != null,
      'job_type': _jobType != null,
      'location': (_location ?? '').isNotEmpty,
      'salary': _minSalary != null || _maxSalary != null,
    });
    context.read<JobsBloc>().add(ApplyFiltersEvent(
      query: excludeFilter == 'query' ? null : (_searchController.text.isNotEmpty ? _searchController.text : null),
      location: excludeFilter == 'location' ? null : _location,
      jobType: excludeFilter == 'job_type' ? null : _jobType,
      category: excludeFilter == 'category' ? null : _category,
      industry: excludeFilter == 'industry' ? null : _industry,
      minSalary: excludeFilter == 'salary' ? null : _minSalary,
      maxSalary: excludeFilter == 'salary' ? null : _maxSalary,
    ));
  }

  void _showLocationFilterDialog() {
    // TODO: Implement location filter dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.filterByLocation),
        content: TextField(
          decoration: InputDecoration(
            hintText: context.l10n.enterLocation,
          ),
          onChanged: (value) {
            setState(() {
              _location = value.isNotEmpty ? value : null;
            });
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // Apply the location filter
            },
            child: Text(context.l10n.apply),
          ),
        ],
      ),
    );
  }

  void _showJobTypeFilterDialog() {
    // TODO: Implement job type filter dialog
    final jobTypes = ['Full-Time', 'Part-Time', 'Contract', 'Internship', 'Freelance'];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.filterByJobType),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: jobTypes.length,
            itemBuilder: (context, index) {
              final type = jobTypes[index];
              return RadioListTile<String>(
                title: Text(localizedJobType(context.l10n, type)),
                value: type,
                groupValue: _jobType,
                onChanged: (value) {
                  setState(() {
                    _jobType = value;
                  });
                  Navigator.pop(context);
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.cancel),
          ),
        ],
      ),
    );
  }

  /// Category names by id, from the server (loaded when the picker first opens).
  Map<int, String>? _categories;

  Future<Map<int, String>> _loadCategories() async {
    if (_categories != null) return _categories!;
    final data = await sl<ApiClient>().get('/job-categories');
    final list = data is List ? data : (data is Map && data['data'] is List ? data['data'] as List : const []);
    final map = <int, String>{
      for (final c in list)
        if (c is Map && c['id'] is num && c['name'] is String) (c['id'] as num).toInt(): c['name'] as String,
    };
    if (map.isNotEmpty) _categories = map;
    return map;
  }

  /// Pick a category: applied at once (it was a placeholder dialog, "not yet implemented").
  void _showCategoryFilterDialog() {
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: SizedBox(
          height: MediaQuery.of(sheetContext).size.height * 0.7,
          child: FutureBuilder<Map<int, String>>(
            future: _loadCategories(),
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) return const Center(child: AppLoader());
              final categories = snap.data ?? const <int, String>{};
              if (categories.isEmpty) {
                return Center(child: Text(context.l10n.somethingWentWrong));
              }
              final entries = categories.entries.toList()..sort((a, b) => a.value.compareTo(b.value));
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                    child: Text(context.l10n.filterByCategory, style: Theme.of(context).textTheme.titleMedium),
                  ),
                  Expanded(
                    child: ListView(
                      children: [
                        for (final e in entries)
                          RadioListTile<int>(
                            title: Text(e.value),
                            value: e.key,
                            groupValue: _category,
                            onChanged: (value) {
                              Navigator.pop(sheetContext);
                              setState(() => _category = value);
                              _applyCurrentFilters();
                            },
                          ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  void _showSalaryFilterDialog() {
    // TODO: Implement salary filter dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.filterBySalary),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: InputDecoration(
                labelText: context.l10n.minimumSalary,
                hintText: context.l10n.enterMinimumSalary,
              ),
              keyboardType: TextInputType.number,
              onChanged: (value) {
                if (value.isNotEmpty) {
                  setState(() {
                    _minSalary = int.tryParse(value);
                  });
                } else {
                  setState(() {
                    _minSalary = null;
                  });
                }
              },
            ),
            const SizedBox(height: 16),
            TextField(
              decoration: InputDecoration(
                labelText: context.l10n.maximumSalary,
                hintText: context.l10n.enterMaximumSalary,
              ),
              keyboardType: TextInputType.number,
              onChanged: (value) {
                if (value.isNotEmpty) {
                  setState(() {
                    _maxSalary = int.tryParse(value);
                  });
                } else {
                  setState(() {
                    _maxSalary = null;
                  });
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // Apply the salary filter
            },
            child: Text(context.l10n.apply),
          ),
        ],
      ),
    );
  }

  /// Opens Job Alerts; with something typed in the search, a new alert starts from it.
  void _openJobAlerts() {
    final keywords = _searchController.text.trim();
    context.pushNamed(
      AppRouter.jobAlerts,
      extra: keywords.isEmpty && (_location?.isEmpty ?? true)
          ? null
          : {'keywords': keywords, 'location': _location},
    );
  }

  Widget _buildJobDetail(IconData icon, String text, {Color? color}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color ?? Theme.of(context).colorScheme.onSurfaceVariant),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            style: TextStyle(color: color ?? Theme.of(context).colorScheme.onSurfaceVariant),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  // Skeleton loading widget for job cards
  Widget _buildSkeletonJobCard() {
    return Card(
      margin: const EdgeInsets.only(bottom: 16.0),
      child: Container(
        width: double.infinity,
        height: 210, // Increased height to prevent overflow
        child: Skeleton(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: SingleChildScrollView(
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
                Container(
                  width: double.infinity,
                  height: 12,
                  color: Theme.of(context).colorScheme.surface,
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

                // Button placeholder
                Container(
                  width: double.infinity,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(4.0),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ));
  }
}
