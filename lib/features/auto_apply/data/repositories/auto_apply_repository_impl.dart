import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/auto_apply_status.dart';
import '../../domain/repositories/auto_apply_repository.dart';
import '../datasources/auto_apply_data_source.dart';

class AutoApplyRepositoryImpl implements AutoApplyRepository {
  final AutoApplyDataSource dataSource;
  final NetworkInfo networkInfo;

  AutoApplyRepositoryImpl({required this.dataSource, required this.networkInfo});

  @override
  Future<Either<Failure, AutoApplyStatus>> getStatus() async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure('No internet connection'));
    }
    try {
      return Right(await dataSource.getStatus());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, AutoApplyConfig>> updateSettings({
    bool? enabled,
    int? maxApplicationsPerDay,
    int? minMatchPercentage,
    bool? applyToRemoteOnly,
    List<String>? preferredJobTitles,
    List<String>? preferredLocations,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure('No internet connection'));
    }
    try {
      final config = await dataSource.updateSettings({
        if (enabled != null) 'enabled': enabled,
        if (maxApplicationsPerDay != null) 'max_applications_per_day': maxApplicationsPerDay,
        if (minMatchPercentage != null) 'min_match_percentage': minMatchPercentage,
        if (applyToRemoteOnly != null) 'apply_to_remote_only': applyToRemoteOnly,
        if (preferredJobTitles != null) 'preferred_job_titles': preferredJobTitles,
        if (preferredLocations != null) 'preferred_locations': preferredLocations,
      });
      return Right(config);
    } on AuthException {
      // The API answers 403 when the plan doesn't include Auto-Apply.
      return const Left(ServerFailure('Auto-Apply is not available on your current plan.'));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('An unexpected error occurred'));
    }
  }
}
