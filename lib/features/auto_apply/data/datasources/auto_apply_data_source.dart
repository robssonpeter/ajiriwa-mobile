import '../../domain/entities/auto_apply_status.dart';
import '../models/auto_apply_status_model.dart';

abstract class AutoApplyDataSource {
  Future<AutoApplyStatusModel> getStatus();

  /// [fields] uses the API's snake_case keys; only the keys present are changed.
  Future<AutoApplyConfigModel> updateSettings(Map<String, dynamic> fields);

  /// What Auto-Apply sent on [day].
  Future<List<AutoAppliedJob>> appliedOn(DateTime day);

  /// Real job titles on Ajiriwa containing [query] (for the roles typeahead).
  Future<List<String>> jobTitles(String query);

  /// Roles suggested by AI from the candidate's CV.
  Future<List<String>> suggestTitles();
}
