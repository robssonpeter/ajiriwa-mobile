import '../models/auto_apply_status_model.dart';

abstract class AutoApplyDataSource {
  Future<AutoApplyStatusModel> getStatus();

  /// [fields] uses the API's snake_case keys; only the keys present are changed.
  Future<AutoApplyConfigModel> updateSettings(Map<String, dynamic> fields);
}
