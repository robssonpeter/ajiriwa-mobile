import '../models/dashboard_model.dart';

/// Data source interface for dashboard data
abstract class DashboardDataSource {
  /// Get dashboard data from the API
  Future<DashboardModel> getDashboard();

  /// The last dashboard this profile loaded on this phone, if any
  Future<DashboardModel?> getCachedDashboard();
}