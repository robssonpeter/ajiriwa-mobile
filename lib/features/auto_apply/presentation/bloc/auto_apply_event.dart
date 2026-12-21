import 'package:equatable/equatable.dart';

import '../../domain/entities/auto_apply_status.dart';

abstract class AutoApplyEvent extends Equatable {
  const AutoApplyEvent();
  @override
  List<Object?> get props => [];
}

class LoadAutoApplyEvent extends AutoApplyEvent {}

/// Partial settings update: only the fields set on [patch] are changed.
class UpdateAutoApplySettingsEvent extends AutoApplyEvent {
  final AutoApplyPatch patch;

  const UpdateAutoApplySettingsEvent(this.patch);

  @override
  List<Object?> get props => [patch];
}
