import 'package:equatable/equatable.dart';

import '../../domain/entities/pre_apply_analysis.dart';

abstract class PreApplyState extends Equatable {
  const PreApplyState();
  @override
  List<Object?> get props => [];
}

class PreApplyInitial extends PreApplyState {}

class PreApplyLoading extends PreApplyState {}

class PreApplyAnalyzing extends PreApplyState {}

class PreApplyLoaded extends PreApplyState {
  final PreApplyAnalysis analysis;

  /// A re-check was refused (not included, or this job's free re-checks are used up): the last
  /// analysis stays on screen with an offer to buy again.
  final bool recheckLocked;
  const PreApplyLoaded(this.analysis, {this.recheckLocked = false});
  @override
  List<Object?> get props => [analysis, recheckLocked];
}

class PreApplyNoExisting extends PreApplyState {}

class PreApplyError extends PreApplyState {
  final String message;
  final bool isSubscriptionRequired;
  const PreApplyError(this.message, {this.isSubscriptionRequired = false});
  @override
  List<Object?> get props => [message, isSubscriptionRequired];
}
