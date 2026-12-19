import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/auto_apply_status.dart';

abstract class AutoApplyRepository {
  Future<Either<Failure, AutoApplyStatus>> getStatus();

  /// Partial update: only the arguments passed are changed.
  Future<Either<Failure, AutoApplyConfig>> updateSettings({
    bool? enabled,
    int? maxApplicationsPerDay,
    int? minMatchPercentage,
    bool? applyToRemoteOnly,
    List<String>? preferredJobTitles,
    List<String>? preferredLocations,
  });
}
