import 'package:ajiriwa/core/error/failures.dart';
import 'package:ajiriwa/features/dashboard/domain/entities/dashboard.dart';
import 'package:ajiriwa/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:ajiriwa/features/dashboard/presentation/bloc/bloc.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';

Dashboard _dash(int applications) => Dashboard(
      profileCompletion: const ProfileCompletion(percentage: 80, missingSections: []),
      recommendedJobs: const [],
      recentApplications: const [],
      jobMatchCount: 0,
      autoAppliedCount: 0,
      totalApplicationsCount: applications,
      unreadNotificationsCount: 0,
    );

class _Repo implements DashboardRepository {
  final Dashboard? cached;
  final Either<Failure, Dashboard> fresh;
  _Repo({this.cached, required this.fresh});

  @override
  Future<Dashboard?> getCachedDashboard() async => cached;

  @override
  Future<Either<Failure, Dashboard>> getDashboard() async => fresh;
}

void main() {
  blocTest<DashboardBloc, DashboardState>(
    'opens on the last dashboard at once, then shows the fresh one',
    build: () => DashboardBloc(dashboardRepository: _Repo(cached: _dash(1), fresh: Right(_dash(2)))),
    act: (b) => b.add(LoadDashboardEvent()),
    expect: () => [DashboardLoaded(_dash(1)), DashboardLoaded(_dash(2))],
  );

  blocTest<DashboardBloc, DashboardState>(
    'offline with a saved dashboard: keeps it instead of an error',
    build: () => DashboardBloc(
        dashboardRepository: _Repo(cached: _dash(1), fresh: const Left(NetworkFailure('No internet connection')))),
    act: (b) => b.add(LoadDashboardEvent()),
    expect: () => [DashboardLoaded(_dash(1))],
  );

  blocTest<DashboardBloc, DashboardState>(
    'first time on this phone: the skeleton, then the dashboard',
    build: () => DashboardBloc(dashboardRepository: _Repo(fresh: Right(_dash(2)))),
    act: (b) => b.add(LoadDashboardEvent()),
    expect: () => [DashboardLoading(), DashboardLoaded(_dash(2))],
  );

  blocTest<DashboardBloc, DashboardState>(
    'pull to refresh keeps the dashboard on screen while it reloads',
    build: () => DashboardBloc(dashboardRepository: _Repo(fresh: Right(_dash(3)))),
    seed: () => DashboardLoaded(_dash(2)),
    act: (b) => b.add(LoadDashboardEvent()),
    expect: () => [DashboardLoaded(_dash(3))],
  );
}
