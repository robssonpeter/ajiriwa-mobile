import 'package:ajiriwa/features/resume/domain/utils/gender.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('genderFromServer', () {
    test('1 is male and 2 is female, as numbers or text', () {
      expect(genderFromServer(1), 'male');
      expect(genderFromServer('1'), 'male');
      expect(genderFromServer(2), 'female');
      expect(genderFromServer('2'), 'female');
    });

    test('anything else is not set, never female', () {
      // The server sends an empty string when the gender has never been chosen.
      expect(genderFromServer(''), isNull);
      expect(genderFromServer(null), isNull);
      expect(genderFromServer(0), isNull);
      expect(genderFromServer('other'), isNull);
    });
  });

  group('genderToServer', () {
    test('only the two choices have a number', () {
      expect(genderToServer('male'), 1);
      expect(genderToServer('female'), 2);
    });

    test('an unset or unknown value is not sent as female', () {
      expect(genderToServer(null), isNull);
      expect(genderToServer('other'), isNull);
      expect(genderToServer('prefer_not_to_say'), isNull);
    });
  });
}
