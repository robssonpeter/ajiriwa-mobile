import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/app_notification.dart';

abstract class NotificationRepository {
  Future<Either<Failure, NotificationPage>> getPage(int page);

  Future<Either<Failure, void>> markRead(String id);

  Future<Either<Failure, void>> markAllRead();
}
