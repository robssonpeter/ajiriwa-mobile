import 'package:ajiriwa/features/applications/data/models/application_details_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a draft application with empty fields still parses', () {
    // Shaped like a draft: no application date, status text, time-ago or company imagery.
    final json = <String, dynamic>{
      'id': 4800,
      'job_id': 9,
      'candidate_id': 2,
      'cover_letter': null,
      'status': 0,
      'created_at': '2026-11-27 10:00:00',
      'updated_at': null,
      'auto_applied': false,
      'applied_on': null,
      'application_date': null,
      'application_date_time': null,
      'application_status': 'Drafted',
      'current_status': null,
      'time_ago': null,
      'attachments': null,
      'screening_responses': null,
      'job': {
        'id': 9,
        'title': 'System Developer',
        'job_type': 1,
        'deadline': null,
        'company_id': 5,
        'applied': null,
        'closing_time': null,
        'company': {'id': 5, 'name': 'VOOM COMPANY LIMITED', 'logo_url': null, 'cover_url': null, 'media': null},
        'type': {'id': 1, 'name': 'Full-Time'},
      },
    };

    final details = ApplicationDetailsModel.fromJson(json);

    expect(details.id, 4800);
    expect(details.coverLetter, '');
    expect(details.autoApplied, 0);
    expect(details.appliedOn, '');
    expect(details.applicationStatus, 'Drafted');
    expect(details.job.title, 'System Developer');
    expect(details.job.company.name, 'VOOM COMPANY LIMITED');
    expect(details.job.company.logoUrl, '');
    expect(details.attachments, isEmpty);
  });

  test('a missing job or company does not throw', () {
    final details = ApplicationDetailsModel.fromJson({'id': 1, 'job': null});
    expect(details.job.title, 'Job no longer available');
    expect(details.job.company.name, 'Unknown company');
  });
}
