import 'package:ajiriwa/features/jobs/data/models/jobs_response_model.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _job(int id, {Object? location = 'Dar es Salaam', Object? slug}) => {
      'id': id,
      'slug': slug ?? 'job-$id',
      'title': 'Job $id',
      'company_name': 'Acme',
      'location': location,
      'job_type': 'Full-Time',
      'posted_timeago': '1 hour ago',
      'company_logo_url': null,
      'is_applied': false,
      'is_saved': null,
    };

void main() {
  test('a job with no location still parses (remote or unspecified listings)', () {
    final response = JobsResponseModel.fromJson({
      'data': [_job(1, location: null), _job(2)],
      'sponsored_jobs': [],
      'meta': {'page': 1, 'per_page': 20, 'total': 2, 'has_more': false},
    });

    expect(response.jobs.map((j) => j.id), [1, 2]);
    expect(response.jobs.first.location, '');
    expect(response.jobs.first.isSaved, isFalse);
  });

  test('one unreadable listing is skipped instead of failing the whole list', () {
    final response = JobsResponseModel.fromJson({
      'data': [
        _job(1),
        {'title': 'no id at all'},
        _job(3),
      ],
      'sponsored_jobs': null,
      'meta': null,
    });

    expect(response.jobs.map((j) => j.id), [1, 3]);
    expect(response.sponsoredJobs, isEmpty);
    expect(response.hasMore, isFalse);
  });
}
