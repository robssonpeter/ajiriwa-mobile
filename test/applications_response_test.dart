import 'package:ajiriwa/features/applications/data/models/applications_response_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a person with no applications yet gets an empty list, not an error', () {
    // What Laravel's paginator sends when there are no results: from and to are null.
    final response = ApplicationsResponseModel.fromJson({
      'current_page': 1,
      'data': [],
      'first_page_url': 'https://www.ajiriwa.net/api/v1/applications?page=1',
      'from': null,
      'last_page': 1,
      'last_page_url': 'https://www.ajiriwa.net/api/v1/applications?page=1',
      'links': [],
      'next_page_url': null,
      'path': 'https://www.ajiriwa.net/api/v1/applications',
      'per_page': 10,
      'prev_page_url': null,
      'to': null,
      'total': 0,
    });

    expect(response.applications, isEmpty);
    expect(response.total, 0);
    expect(response.from, 0);
    expect(response.to, 0);
  });

  test('a normal page still reads as before', () {
    final response = ApplicationsResponseModel.fromJson({
      'current_page': 2,
      'data': [],
      'first_page_url': 'a',
      'from': 11,
      'last_page': 3,
      'last_page_url': 'b',
      'links': [],
      'next_page_url': 'c',
      'path': 'd',
      'per_page': 10,
      'prev_page_url': 'e',
      'to': 20,
      'total': 25,
    });

    expect(response.currentPage, 2);
    expect(response.from, 11);
    expect(response.to, 20);
    expect(response.total, 25);
    expect(response.nextPageUrl, 'c');
  });
}
