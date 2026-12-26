import '../../features/resume/data/documents_api.dart';
import '../../features/jobs/data/analysis_fixes_api.dart';
import '../../features/assistant/data/assistant_api.dart';
import '../../features/assistant/presentation/assistant_cubit.dart';
import '../../features/assessments/data/assessments_api.dart';
import '../../features/cv_assistant/data/cv_assistant_api.dart';
import '../../features/jobs/data/cover_letter_progress_api.dart';
import '../../features/jobs/data/draft_application_api.dart';
import '../../features/interviews/data/interviews_api.dart';
import '../l10n/locale_controller.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import '../../features/auto_apply/data/datasources/auto_apply_data_source.dart';
import '../../features/auto_apply/data/datasources/auto_apply_data_source_impl.dart';
import '../../features/auto_apply/data/repositories/auto_apply_repository_impl.dart';
import '../../features/auto_apply/domain/repositories/auto_apply_repository.dart';
import '../../features/auto_apply/presentation/bloc/auto_apply_bloc.dart';
import '../../features/notifications/data/datasources/notification_data_source.dart';
import '../../features/notifications/data/repositories/notification_repository_impl.dart';
import '../../features/notifications/domain/repositories/notification_repository.dart';
import '../../features/notifications/presentation/bloc/notifications_bloc.dart';
import '../../features/profile/data/notification_preferences_api.dart';
import '../../features/payments/data/payments_api.dart';
import '../../features/payments/data/store_billing.dart';
import '../config/app_config.dart';
import '../push/push_service.dart';
import '../theme/theme_controller.dart';
import '../utils/app_logger.dart';

import '../../features/auth/data/datasources/auth_data_source.dart';
import '../../features/auth/data/datasources/auth_data_source_impl.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/dashboard/data/datasources/dashboard_data_source.dart';
import '../../features/dashboard/data/datasources/dashboard_data_source_impl.dart';
import '../../features/dashboard/data/repositories/dashboard_repository_impl.dart';
import '../../features/dashboard/domain/repositories/dashboard_repository.dart';
import '../../features/dashboard/presentation/bloc/dashboard_bloc.dart';
import '../../features/jobs/data/datasources/job_data_source.dart';
import '../../features/jobs/data/datasources/job_data_source_impl.dart';
import '../../features/jobs/data/repositories/job_repository_impl.dart';
import '../../features/jobs/domain/repositories/job_repository.dart';
import '../../features/jobs/presentation/bloc/apply_bloc.dart';
import '../../features/jobs/presentation/bloc/job_bloc.dart';
import '../../features/jobs/presentation/bloc/jobs_bloc.dart';
import '../../features/applications/data/datasources/application_data_source.dart';
import '../../features/applications/data/datasources/application_data_source_impl.dart';
import '../../features/applications/data/repositories/application_repository_impl.dart';
import '../../features/applications/domain/repositories/application_repository.dart';
import '../../features/applications/presentation/bloc/applications_bloc.dart';
import '../../features/applications/presentation/bloc/application_details_bloc.dart';
import '../../features/saved_jobs/presentation/bloc/saved_jobs_bloc.dart';
import '../../features/resume/data/datasources/resume_remote_data_source.dart';
import '../../features/resume/data/datasources/resume_remote_data_source_impl.dart';
import '../../features/resume/data/repositories/resume_repository_impl.dart';
import '../../features/resume/domain/repositories/resume_repository.dart';
import '../../features/resume/presentation/bloc/bloc.dart';
import '../../features/cv_optimization/data/datasources/cv_optimization_data_source.dart';
import '../../features/cv_optimization/data/datasources/cv_optimization_data_source_impl.dart';
import '../../features/cv_optimization/data/repositories/cv_optimization_repository_impl.dart';
import '../../features/cv_optimization/domain/repositories/cv_optimization_repository.dart';
import '../../features/cv_optimization/presentation/bloc/cv_optimization_bloc.dart';
import '../../features/job_alerts/data/datasources/job_alert_data_source.dart';
import '../../features/job_alerts/data/datasources/job_alert_data_source_impl.dart';
import '../../features/job_alerts/data/repositories/job_alert_repository_impl.dart';
import '../../features/job_alerts/domain/repositories/job_alert_repository.dart';
import '../../features/job_alerts/presentation/bloc/job_alerts_bloc.dart';
import '../../features/jobs/presentation/bloc/pre_apply_bloc.dart';
import '../../features/onboarding/data/datasources/onboarding_data_source.dart';
import '../../features/onboarding/data/datasources/onboarding_data_source_impl.dart';
import '../../features/onboarding/data/repositories/onboarding_repository_impl.dart';
import '../../features/onboarding/domain/repositories/onboarding_repository.dart';
import '../../features/onboarding/presentation/bloc/onboarding_bloc.dart';
import '../network/api_client.dart';
import '../network/network_info.dart';
import '../network/network_info_impl.dart';

/// Service locator instance
final sl = GetIt.instance;

/// Initialize dependencies
Future<void> init() async {
  // Features - Auth
  // Bloc
  sl.registerFactory(
    () => AuthBloc(authRepository: sl(), pushService: sl()),
  );

  // Repositories
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  // Data sources
  sl.registerLazySingleton<AuthDataSource>(
    () => AuthDataSourceImpl(
      apiClient: sl(),
    ),
  );

  // Features - Dashboard
  // Bloc
  sl.registerFactory(
    () => DashboardBloc(dashboardRepository: sl()),
  );

  // Repositories
  sl.registerLazySingleton<DashboardRepository>(
    () => DashboardRepositoryImpl(
      remoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  // Data sources
  sl.registerLazySingleton<DashboardDataSource>(
    () => DashboardDataSourceImpl(
      apiClient: sl(),
    ),
  );

  // Features - Jobs
  // Bloc
  sl.registerFactory(
    () => JobBloc(jobRepository: sl()),
  );

  sl.registerFactory(
    () => JobsBloc(jobRepository: sl()),
  );

  sl.registerFactory(
    () => ApplyBloc(jobRepository: sl()),
  );

  // Repositories
  sl.registerLazySingleton<JobRepository>(
    () => JobRepositoryImpl(
      remoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  // Data sources
  sl.registerLazySingleton<JobDataSource>(
    () => JobDataSourceImpl(
      apiClient: sl(),
    ),
  );

  // Features - Applications
  // Bloc
  sl.registerFactory(
    () => ApplicationsBloc(applicationRepository: sl()),
  );

  sl.registerFactory(
    () => ApplicationDetailsBloc(applicationRepository: sl()),
  );

  // Repositories
  sl.registerLazySingleton<ApplicationRepository>(
    () => ApplicationRepositoryImpl(
      remoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  // Data sources
  sl.registerLazySingleton<ApplicationDataSource>(
    () => ApplicationDataSourceImpl(
      apiClient: sl(),
    ),
  );

  // Features - Saved Jobs
  // Bloc
  sl.registerFactory(
    () => SavedJobsBloc(jobRepository: sl()),
  );

  // Features - Resume
  // Bloc
  sl.registerFactory(
    () => ResumeBloc(repository: sl()),
  );

  // Repositories
  sl.registerLazySingleton<ResumeRepository>(
    () => ResumeRepositoryImpl(
      remoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  // Data sources
  sl.registerLazySingleton<ResumeRemoteDataSource>(
    () => ResumeRemoteDataSourceImpl(
      apiClient: sl(),
    ),
  );

  // Features - CV Optimization
  sl.registerFactory(
    () => CvOptimizationBloc(repository: sl()),
  );
  sl.registerLazySingleton<CvOptimizationRepository>(
    () => CvOptimizationRepositoryImpl(dataSource: sl()),
  );
  sl.registerLazySingleton<CvOptimizationDataSource>(
    () => CvOptimizationDataSourceImpl(apiClient: sl()),
  );

  // Features - Job Alerts
  sl.registerFactory(
    () => JobAlertsBloc(repository: sl()),
  );

  // Features - Notifications
  sl.registerFactory(() => NotificationsBloc(repository: sl()));
  sl.registerLazySingleton<NotificationRepository>(
    () => NotificationRepositoryImpl(dataSource: sl(), networkInfo: sl()),
  );
  sl.registerLazySingleton<NotificationDataSource>(
    () => NotificationDataSourceImpl(apiClient: sl()),
  );

  // Features - Auto-Apply
  sl.registerFactory(
    () => AutoApplyBloc(repository: sl()),
  );
  sl.registerLazySingleton<AutoApplyRepository>(
    () => AutoApplyRepositoryImpl(dataSource: sl(), networkInfo: sl()),
  );
  sl.registerLazySingleton<AutoApplyDataSource>(
    () => AutoApplyDataSourceImpl(apiClient: sl()),
  );
  sl.registerLazySingleton<JobAlertRepository>(
    () => JobAlertRepositoryImpl(dataSource: sl(), networkInfo: sl()),
  );
  sl.registerLazySingleton<JobAlertDataSource>(
    () => JobAlertDataSourceImpl(apiClient: sl()),
  );

  // Features - Pre-Apply Analysis (uses JobRepository which is already registered)
  sl.registerFactory(
    () => PreApplyBloc(jobRepository: sl()),
  );

  // Onboarding
  sl.registerFactory(() => OnboardingBloc(repository: sl()));
  sl.registerLazySingleton<OnboardingRepository>(
    () => OnboardingRepositoryImpl(dataSource: sl()),
  );
  sl.registerLazySingleton<OnboardingDataSource>(
    () => OnboardingDataSourceImpl(apiClient: sl()),
  );

  // Core
  sl.registerLazySingleton<NetworkInfo>(() {
    try {
      // Try to create a NetworkInfoImpl with Connectivity
      return NetworkInfoImpl(Connectivity());
    } on MissingPluginException catch (e) {
      appLogger.w('Connectivity plugin unavailable: ${e.message}');
      return _MockNetworkInfo();
    } catch (e) {
      appLogger.e('Unexpected error initializing Connectivity', error: e);
      return _MockNetworkInfo();
    }
  });

  sl.registerLazySingleton(() => InterviewsApi(apiClient: sl()));
  sl.registerLazySingleton(() => DraftApplicationApi(apiClient: sl()));
  sl.registerLazySingleton(() => CoverLetterProgressApi(apiClient: sl()));
  sl.registerLazySingleton(() => AssessmentsApi(apiClient: sl()));
  sl.registerLazySingleton(() => CvAssistantApi(apiClient: sl()));
  sl.registerLazySingleton(() => AnalysisFixesApi(apiClient: sl()));
  // The Ajiriwa assistant: one conversation per app run, kept when the chat is closed
  sl.registerLazySingleton<AssistantApi>(() => AssistantApiImpl(sl()));
  sl.registerLazySingleton(
    () => AssistantCubit(api: sl(), language: () => sl<LocaleController>().value.languageCode),
  );

  sl.registerLazySingleton(
    () => ApiClient(
      dio: sl(),
      secureStorage: sl(),
      languageCode: () => sl<LocaleController>().value.languageCode,
    ),
  );

  sl.registerLazySingleton(() => PushService(apiClient: sl()));
  sl.registerLazySingleton(() => ThemeController());
  sl.registerLazySingleton(() => LocaleController());
  sl.registerLazySingleton(() => AppConfig(apiClient: sl()));
  sl.registerLazySingleton(() => PaymentsApi(apiClient: sl()));
  sl.registerLazySingleton(() => DocumentsApi(apiClient: sl()));
  // Google Play Billing for the "store" payment mode (one-off purchases)
  sl.registerLazySingleton(() => StoreBilling(api: sl()));
  sl.registerLazySingleton(() => NotificationPreferencesApi(apiClient: sl()));

  // External
  sl.registerLazySingleton(() => Dio());
  sl.registerLazySingleton(() => const FlutterSecureStorage());
}

/// Mock implementation of NetworkInfo that always returns connected
class _MockNetworkInfo implements NetworkInfo {
  @override
  Future<bool> get isConnected async => true;
}
