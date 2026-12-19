import 'package:equatable/equatable.dart';

abstract class AutoApplyEvent extends Equatable {
  const AutoApplyEvent();
  @override
  List<Object?> get props => [];
}

class LoadAutoApplyEvent extends AutoApplyEvent {}

/// Partial settings update: only the fields passed are changed.
class UpdateAutoApplySettingsEvent extends AutoApplyEvent {
  final bool? enabled;
  final int? maxApplicationsPerDay;
  final int? minMatchPercentage;
  final bool? applyToRemoteOnly;
  final List<String>? preferredJobTitles;
  final List<String>? preferredLocations;

  const UpdateAutoApplySettingsEvent({
    this.enabled,
    this.maxApplicationsPerDay,
    this.minMatchPercentage,
    this.applyToRemoteOnly,
    this.preferredJobTitles,
    this.preferredLocations,
  });

  @override
  List<Object?> get props => [
        enabled,
        maxApplicationsPerDay,
        minMatchPercentage,
        applyToRemoteOnly,
        preferredJobTitles,
        preferredLocations,
      ];
}
