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
  Future<Either<Failure, AutoApplyConfig>> updateSettings(AutoApplyPatch patch) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure('No internet connection'));
    }
    try {
      return Right(await dataSource.updateSettings(patch.toJson()));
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
