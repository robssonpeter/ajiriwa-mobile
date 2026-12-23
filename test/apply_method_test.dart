import 'package:ajiriwa/features/jobs/presentation/screens/apply_screen.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the platform\'s own jobs and jobs taken by email are applied to in the app', () {
    expect(appliesInApp('ajiriwa'), isTrue);
    expect(appliesInApp('email'), isTrue);
  });

  test('a job taken on the employer\'s own site or by instructions is not', () {
    expect(appliesInApp('url'), isFalse);
    expect(appliesInApp('external_url'), isFalse);
    expect(appliesInApp('description'), isFalse);
    expect(appliesInApp('instructions'), isFalse);
  });
}
