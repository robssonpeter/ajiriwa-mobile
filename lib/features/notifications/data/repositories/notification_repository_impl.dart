import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/repositories/notification_repository.dart';
import '../datasources/notification_data_source.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final NotificationDataSource dataSource;
  final NetworkInfo networkInfo;

  NotificationRepositoryImpl({required this.dataSource, required this.networkInfo});

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() call) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure('No internet connection'));
    }
    try {
      return Right(await call());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, NotificationPage>> getPage(int page) => _guard(() => dataSource.getPage(page));

  @override
  Future<Either<Failure, void>> markRead(String id) => _guard(() => dataSource.markRead(id));

  @override
  Future<Either<Failure, void>> markAllRead() => _guard(() => dataSource.markAllRead());
}
