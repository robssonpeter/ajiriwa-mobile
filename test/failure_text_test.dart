import 'package:ajiriwa/core/error/failures.dart';
import 'package:ajiriwa/core/l10n/failure_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() => FailureText.languageCode = 'en');

  test('standard messages are shown in the app language', () {
    FailureText.languageCode = 'sw';

    expect(const NetworkFailure('No internet connection').toString(), 'Huna mtandao');
    expect(const NetworkFailure('Connection timeout').message, 'Muda wa muunganisho umeisha');
    expect(const ServerFailure().message, 'Hitilafu ya seva');
    expect(const ServerFailure('An unexpected error occurred').toString(), 'Kuna tatizo lisilotarajiwa');
    expect(const AuthFailure().toString(), 'Hitilafu ya kuingia');
    expect(const FeatureLockedFailure().message, 'Haijajumuishwa kwenye mpango wako wa sasa.');
  });

  test('English stays English', () {
    expect(const NetworkFailure('No internet connection').toString(), 'No internet connection');
    expect(const ServerFailure().message, 'Server error');
  });

  test('a message written by the server is never changed', () {
    FailureText.languageCode = 'sw';

    expect(const ServerFailure('The email has already been taken.').toString(), 'The email has already been taken.');
    expect(FailureText.localize('Used your free optimization.'), 'Used your free optimization.');
  });

  test('switching language takes effect on the next message', () {
    const failure = NetworkFailure('No internet connection');

    FailureText.languageCode = 'sw';
    final swahili = failure.toString();
    FailureText.languageCode = 'en';

    expect(swahili, 'Huna mtandao');
    expect(failure.toString(), 'No internet connection');
  });
}
