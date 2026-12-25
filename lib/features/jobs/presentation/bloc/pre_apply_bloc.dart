import '../../../../core/error/failures.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/job_repository.dart';
import 'pre_apply_event.dart';
import 'pre_apply_state.dart';
import '../../../../core/analytics/activity_tracker.dart';

class PreApplyBloc extends Bloc<PreApplyEvent, PreApplyState> {
  final JobRepository jobRepository;

  PreApplyBloc({required this.jobRepository}) : super(PreApplyInitial()) {
    on<LoadExistingAnalysisEvent>(_onLoadExisting);
    on<RunAnalysisEvent>(_onRunAnalysis);
  }

  Future<void> _onLoadExisting(
    LoadExistingAnalysisEvent event,
    Emitter<PreApplyState> emit,
  ) async {
    emit(PreApplyLoading());
    final result = await jobRepository.getAnalysis(event.jobSlug);
    result.fold(
      (failure) => emit(PreApplyNoExisting()),
      (analysis) {
        if (analysis == null) {
          emit(PreApplyNoExisting());
        } else {
          emit(PreApplyLoaded(analysis));
        }
      },
    );
  }

  Future<void> _onRunAnalysis(
    RunAnalysisEvent event,
    Emitter<PreApplyState> emit,
  ) async {
    final last = state is PreApplyLoaded ? (state as PreApplyLoaded).analysis : null;
    ActivityTracker.instance.track('analysis_run', props: {'recheck': last != null});
    emit(PreApplyAnalyzing());
    final result = await jobRepository.analyzeApplication(
      jobSlug: event.jobSlug,
      coverLetter: event.coverLetter,
      screeningResponses: event.screeningResponses,
      cvOptimizationId: event.cvOptimizationId,
    );
    result.fold(
      (failure) {
        final isSubRequired =
            failure is FeatureLockedFailure || failure.message.toLowerCase().contains('subscription');
        // A refused re-check keeps the last analysis on screen, with the offer to buy again.
        if (isSubRequired && last != null) {
          emit(PreApplyLoaded(last, recheckLocked: true));
          return;
        }
        emit(PreApplyError(failure.message, isSubscriptionRequired: isSubRequired));
      },
      (analysis) => emit(PreApplyLoaded(analysis)),
    );
  }
}
