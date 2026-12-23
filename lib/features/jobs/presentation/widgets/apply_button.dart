import '../../../../core/widgets/sign_in_required.dart';
import '../../../../core/l10n/locale_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/utils/deadline.dart';
import '../../domain/entities/job_details.dart';
import '../bloc/bloc.dart';
import '../bloc/job_event.dart';
import '../../../applications/presentation/screens/application_details_screen.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../auth/presentation/widgets/choose_cv_sheet.dart';
import '../../../cv_assistant/presentation/cv_locked_dialog.dart';

/// Apply button widget
class ApplyButton extends StatelessWidget {
  /// Job details
  final JobDetails jobDetails;

  /// Constructor
  const ApplyButton({
    Key? key,
    required this.jobDetails,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ApplyBloc, ApplyState>(
      builder: (context, state) {
        // If the job is already applied, show "Already Applied" button
        if (jobDetails.applied) {
          return _buildAlreadyAppliedButton(context);
        }

        // If the job has expired or past deadline, show "Closed" button
        if (jobDetails.expired || isDeadlinePassed(jobDetails.deadline)) {
          return _buildClosedButton(context);
        }

        // Handle different apply states
        if (state is ApplyCheckingEligibility) {
          return _buildLoadingButton(context);
        } else if (state is ApplyEligibilityReady) {
          return _buildEligibilityButton(context, state);
        } else if (state is ApplySubmitting) {
          return _buildSubmittingButton(context);
        } else if (state is ApplyFailure) {
          return _buildFailureButton(context, state);
        } else {
          // Default "Apply Now" button
          return _buildApplyNowButton(context);
        }
      },
    );
  }

  /// Build "Already Applied" button: says so up front and opens the application
  Widget _buildAlreadyAppliedButton(BuildContext context) {
    final applicationId = jobDetails.applicationId;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 18),
            const SizedBox(width: 6),
            Text(
              context.l10n.alreadyAppliedTitle,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 56.0,
          child: ElevatedButton(
            onPressed: () async {
              if (applicationId == null) return context.go(AppRouter.applicationsPath);
              // true: the application was withdrawn there, so the job can be applied to again
              final withdrawn = await ApplicationDetailsScreen.open(Navigator.of(context), applicationId);
              if (withdrawn == true && context.mounted) {
                context.read<JobBloc>().add(LoadJobDetailsEvent(jobDetails.slug));
              }
            },
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              backgroundColor: Colors.blue.withValues(alpha: 0.18),
            ),
            child: Text(
              context.l10n.viewApplication,
              style: const TextStyle(fontSize: 16, color: Colors.blue),
            ),
          ),
        ),
      ],
    );
  }

  /// Build "Closed" button
  Widget _buildClosedButton(BuildContext context) {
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
          context.l10n.closedLabel,
          style: TextStyle(fontSize: 16, color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ),
    );
  }

  /// Build loading button
  Widget _buildLoadingButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56.0,
      child: ElevatedButton(
        onPressed: null, // Disabled while loading
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16.0),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
            SizedBox(width: 10),
            Text(
              context.l10n.checkingEligibility,
              style: TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  /// Build eligibility button
  Widget _buildEligibilityButton(BuildContext context, ApplyEligibilityReady state) {
    if (state.eligible) {
      return _buildApplyNowButton(context);
    } else if (state.details.cvLocked) {
      // The CV came from the CV assistant and is locked until a plan is bought.
      return _buildLockedCvButton(context);
    } else if ((state.details.reason ?? '').toLowerCase().contains('closed')) {
      // The server says the job is closed; there is no profile problem to report.
      return _buildClosedButton(context);
    } else {
      // Not eligible, show "Complete Profile to Apply" button
      final percentage = state.details.profileCompletion.percentage;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: double.infinity,
            height: 56.0,
            child: ElevatedButton(
              // The Profile Builder walks through each section of the profile.
              onPressed: () => context.pushNamed(AppRouter.resumeEdit),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                backgroundColor: Colors.amber,
              ),
              child: Text(
                context.l10n.completeProfileToApply,
                style: TextStyle(fontSize: 16, color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            context.l10n.profilePercentComplete(percentage),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: 12,
            ),
          ),
          // Another of the person's CVs may be complete: let them apply with that one instead
          if (_otherProfiles(context) != null)
            TextButton.icon(
              onPressed: () => _useAnotherCv(context),
              icon: const Icon(Icons.swap_horiz),
              label: Text(context.l10n.useAnotherCv),
            ),
        ],
      );
    }
  }

  /// The person's CV profiles when they have more than one, else null.
  List<Map<String, dynamic>>? _otherProfiles(BuildContext context) {
    final AuthState auth;
    try {
      auth = context.read<AuthBloc>().state;
    } catch (_) {
      return null; // no sign-in state above (guest browsing, tests)
    }
    final profiles = auth is Authenticated ? auth.user.candidates : null;
    return profiles != null && profiles.length > 1 ? profiles : null;
  }

  /// Switches to the chosen CV and checks again whether it can apply, so a complete one turns the
  /// button into Apply Now without leaving the job.
  Future<void> _useAnotherCv(BuildContext context) async {
    final authBloc = context.read<AuthBloc>();
    final applyBloc = context.read<ApplyBloc>();
    final auth = authBloc.state;
    if (auth is! Authenticated) return;

    final chosen = await showChooseCvSheet(
      context,
      profiles: auth.user.candidates ?? const [],
      selectedId: auth.user.selectedCandidateId,
    );
    if (chosen == null) return;

    authBloc.add(SwitchCandidateEvent(chosen));
    // Requests name the profile the switch stores, so wait for it before checking again.
    try {
      await authBloc.stream
          .firstWhere((s) => s is Authenticated || s is Unauthenticated)
          .timeout(const Duration(seconds: 20));
    } catch (_) {
      return;
    }
    if (!applyBloc.isClosed) applyBloc.add(ApplyEligibilityRequested(jobDetails.id));
  }

  /// The CV is a locked assistant draft: applying needs a plan, as on the website.
  Widget _buildLockedCvButton(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 56.0,
          child: ElevatedButton.icon(
            // Explains, and offers to unlock where this build may sell (a store build never does)
            onPressed: () => showCvLockedDialog(context),
            icon: const Icon(Icons.lock_outline),
            label: Text(context.l10n.unlockCvToApply, style: const TextStyle(fontSize: 16)),
            style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16.0)),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          cvUnlockRoute() == CvUnlockRoute.none ? context.l10n.notSwitchedOn : context.l10n.cvLockedExplanation,
          textAlign: TextAlign.center,
          style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12),
        ),
      ],
    );
  }

  /// Build submitting button
  Widget _buildSubmittingButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56.0,
      child: ElevatedButton(
        onPressed: null, // Disabled while submitting
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16.0),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
            SizedBox(width: 10),
            Text(
              context.l10n.submittingApplication,
              style: TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  /// Build failure button
  Widget _buildFailureButton(BuildContext context, ApplyFailure state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: double.infinity,
          height: 56.0,
          child: ElevatedButton(
            onPressed: () {
              // Get the ApplyBloc
              final applyBloc = context.read<ApplyBloc>();

              // Get the selected candidate ID if available
              int? selectedCandidateId;
              final applyState = applyBloc.state;
              if (applyState is CandidatesLoaded) {
                selectedCandidateId = applyState.selectedCandidateId;
              }

              // Retry eligibility check
              applyBloc.add(ApplyEligibilityRequested(jobDetails.id, candidateId: selectedCandidateId));
            },
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
            ),
            child: const Text(
              'Retry',
              style: TextStyle(fontSize: 16),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          state.message,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.red.shade600,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  /// Build "Apply Now" button, or "Continue application" when the person has a draft for this
  /// job (the server sends its id while is_applied is still false); the flow is the same and the
  /// apply screen restores the draft.
  Widget _buildApplyNowButton(BuildContext context) {
    final hasDraft = jobDetails.applicationId != null && !jobDetails.applied;
    final button = _buildStartApplyingButton(context, hasDraft);
    if (!hasDraft) return button;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.edit_note, size: 20, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 6),
            Text(
              context.l10n.draftSavedLabel,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        const SizedBox(height: 8),
        button,
      ],
    );
  }

  Widget _buildStartApplyingButton(BuildContext context, bool hasDraft) {
    // Check if the user is authenticated
    final token = sl<ApiClient>().getToken();

    // Print job details for debugging
    appLogger.d('ApplyButton._buildApplyNowButton - Job ID: ${jobDetails.id}');
    appLogger.d('ApplyButton._buildApplyNowButton - Job Title: ${jobDetails.title}');
    appLogger.d('ApplyButton._buildApplyNowButton - Job Slug: ${jobDetails.slug}');

    return SizedBox(
      width: double.infinity,
      height: 56.0,
      child: ElevatedButton(
        onPressed: () async {
          // Check if the user is authenticated
          final tokenValue = await token;
          final isAuthenticated = tokenValue != null && tokenValue.isNotEmpty;

          if (!isAuthenticated) {
            // Show login dialog
            _showLoginDialog(context);
            return;
          }

          // Validate job ID
          if (jobDetails.id <= 0) {
            appLogger.d('ApplyButton._buildApplyNowButton - Invalid job ID: ${jobDetails.id}');
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Invalid job ID: ${jobDetails.id}'),
                backgroundColor: Colors.red,
              ),
            );
            return;
          }

          appLogger.d('ApplyButton._buildApplyNowButton - Checking eligibility for job ID: ${jobDetails.id}');

          // Get the ApplyBloc
          final applyBloc = context.read<ApplyBloc>();

          // Get the selected candidate ID if available
          int? selectedCandidateId;
          final applyState = applyBloc.state;
          if (applyState is CandidatesLoaded) {
            selectedCandidateId = applyState.selectedCandidateId;
          }

          // Check eligibility
          applyBloc.add(ApplyEligibilityRequested(jobDetails.id, candidateId: selectedCandidateId));
        },
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16.0),
        ),
        child: Text(
          hasDraft ? context.l10n.continueApplicationLong : context.l10n.applyNow,
          style: TextStyle(fontSize: 16),
        ),
      ),
    );
  }

  /// Asks a guest to sign in or create an account.
  void _showLoginDialog(BuildContext context) => showSignInRequired(context);
}
