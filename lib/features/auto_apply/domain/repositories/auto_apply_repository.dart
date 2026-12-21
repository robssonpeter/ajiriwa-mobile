import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/auto_apply_status.dart';

abstract class AutoApplyRepository {
  Future<Either<Failure, AutoApplyStatus>> getStatus();

  /// Partial update: only the fields set on [patch] are changed.
  Future<Either<Failure, AutoApplyConfig>> updateSettings(AutoApplyPatch patch);
}
