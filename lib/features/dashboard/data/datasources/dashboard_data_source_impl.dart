import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../dashboard_cache.dart';
import '../models/dashboard_model.dart';
import 'dashboard_data_source.dart';

/// Implementation of the DashboardDataSource interface
class DashboardDataSourceImpl implements DashboardDataSource {
  /// API client
  final ApiClient apiClient;

  /// Constructor
  DashboardDataSourceImpl({
    required this.apiClient,
  });

  @override
  Future<DashboardModel> getDashboard() async {
    try {
      final response = await apiClient.get('/dashboard');
      final model = DashboardModel.fromJson(response);
      await DashboardCache.save(await _candidateId(), Map<String, dynamic>.from(response as Map));
      return model;
    } catch (e) {
      if (e is ServerException) {
        throw e;
      } else {
        throw ServerException('Failed to load dashboard data');
      }
    }
  }

  @override
  Future<DashboardModel?> getCachedDashboard() async {
    try {
      final json = await DashboardCache.read(await _candidateId());
      return json == null ? null : DashboardModel.fromJson(json);
    } catch (_) {
      return null; // an old or unreadable copy: load as if there were none
    }
  }

  Future<String?> _candidateId() async {
    try {
      return await apiClient.secureStorage.read(key: ApiClient.candidateIdKey);
    } catch (_) {
      return null;
    }
  }
}