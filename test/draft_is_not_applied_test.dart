import 'package:ajiriwa/features/jobs/data/models/job_apply_context_model.dart';
import 'package:ajiriwa/features/jobs/domain/entities/job_apply_context.dart';
import 'package:flutter_test/flutter_test.dart';

JobApplication _application(String status) => JobApplication(id: 9952, status: status, appliedAt: '2026-12-21');

void main() {
  group('JobApplication', () {
    test('a draft is recognised however the server spells it', () {
      for (final status in ['0', 'draft', 'Drafted', ' 0 ']) {
        expect(_application(status).isDraft, isTrue, reason: status);
      }
      for (final status in ['1', '3', 'Applied']) {
        expect(_application(status).isDraft, isFalse, reason: status);
      }
    });

    test('statuses are shown in words, not numbers', () {
      expect(_application('0').statusLabel, 'Drafted');
      expect(_application('1').statusLabel, 'Applied');
      expect(_application('3').statusLabel, 'Shortlisted');
      expect(_application('Something new').statusLabel, 'Something new');
    });
  });

  test('the application model keeps the status as text', () {
    final model = JobApplicationModel.fromJson({'id': 9952, 'status': 0, 'application_date_time': 'today'});
    expect(model.toEntity().isDraft, isTrue);
  });
}
