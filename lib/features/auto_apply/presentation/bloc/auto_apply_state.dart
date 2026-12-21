import 'package:equatable/equatable.dart';

import '../../domain/entities/auto_apply_status.dart';

abstract class AutoApplyState extends Equatable {
  const AutoApplyState();
  @override
  List<Object?> get props => [];
}

class AutoApplyInitial extends AutoApplyState {}

class AutoApplyLoading extends AutoApplyState {}

/// The screen's data. [error] is a one-off message from a failed save; the previous values
/// stay on screen.
class AutoApplyLoaded extends AutoApplyState {
  final AutoApplyStatus status;
  final bool saving;
  final String? error;

  const AutoApplyLoaded(this.status, {this.saving = false, this.error});

  @override
  List<Object?> get props => [status, saving, error];
}

class AutoApplyError extends AutoApplyState {
  final String message;
  const AutoApplyError(this.message);
  @override
  List<Object?> get props => [message];
}
