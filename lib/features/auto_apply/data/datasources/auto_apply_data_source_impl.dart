import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/utils/app_logger.dart';
import '../models/auto_apply_status_model.dart';
import 'auto_apply_data_source.dart';

class AutoApplyDataSourceImpl implements AutoApplyDataSource {
  final ApiClient apiClient;

  AutoApplyDataSourceImpl({required this.apiClient});

  @override
  Future<AutoApplyStatusModel> getStatus() async {
    try {
      final response = await apiClient.get('/auto-apply');
      if (response == null) throw ServerException('Empty response');
      return AutoApplyStatusModel.fromJson(response as Map<String, dynamic>);
    } catch (e, st) {
      appLogger.e('AutoApplyDataSource.getStatus', error: e, stackTrace: st);
      if (e is ServerException || e is AuthException) rethrow;
      throw ServerException('Failed to load Auto-Apply: ${e.runtimeType}');
    }
  }

  @override
  Future<AutoApplyConfigModel> updateSettings(Map<String, dynamic> fields) async {
    try {
      final response = await apiClient.put('/auto-apply/settings', data: fields);
      if (response == null) throw ServerException('Empty response');
      final settings = (response as Map<String, dynamic>)['settings'] as Map<String, dynamic>;
      return AutoApplyConfigModel.fromJson(settings);
    } catch (e, st) {
      appLogger.e('AutoApplyDataSource.updateSettings', error: e, stackTrace: st);
      if (e is ServerException || e is AuthException) rethrow;
      throw ServerException('Failed to save Auto-Apply settings: ${e.runtimeType}');
    }
  }
}
