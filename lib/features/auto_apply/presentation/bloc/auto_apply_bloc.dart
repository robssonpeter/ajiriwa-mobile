import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/auto_apply_status.dart';
import '../../domain/repositories/auto_apply_repository.dart';
import 'auto_apply_event.dart';
import 'auto_apply_state.dart';

class AutoApplyBloc extends Bloc<AutoApplyEvent, AutoApplyState> {
  final AutoApplyRepository repository;

  AutoApplyBloc({required this.repository}) : super(AutoApplyInitial()) {
    on<LoadAutoApplyEvent>(_onLoad);
    on<UpdateAutoApplySettingsEvent>(_onUpdate);
  }

  Future<void> _onLoad(LoadAutoApplyEvent event, Emitter<AutoApplyState> emit) async {
    final current = state;
    // Keep what's on screen during a pull-to-refresh.
    if (current is! AutoApplyLoaded) emit(AutoApplyLoading());

    final result = await repository.getStatus();
    result.fold(
      (failure) => emit(current is AutoApplyLoaded
          ? AutoApplyLoaded(current.status, error: failure.message)
          : AutoApplyError(failure.message)),
      (status) => emit(AutoApplyLoaded(status)),
    );
  }

  Future<void> _onUpdate(UpdateAutoApplySettingsEvent event, Emitter<AutoApplyState> emit) async {
    final current = state;
    if (current is! AutoApplyLoaded) return;

    emit(AutoApplyLoaded(current.status, saving: true));
    final result = await repository.updateSettings(
      enabled: event.enabled,
      maxApplicationsPerDay: event.maxApplicationsPerDay,
      minMatchPercentage: event.minMatchPercentage,
      applyToRemoteOnly: event.applyToRemoteOnly,
      preferredJobTitles: event.preferredJobTitles,
      preferredLocations: event.preferredLocations,
    );
    result.fold(
      (failure) => emit(AutoApplyLoaded(current.status, error: failure.message)),
      (AutoApplyConfig config) => emit(AutoApplyLoaded(current.status.copyWith(config: config))),
    );
  }
}
