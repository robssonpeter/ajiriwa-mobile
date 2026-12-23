import 'package:ajiriwa/features/interviews/domain/interview_invite.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('reading the time an employer typed', () {
    test('24-hour times', () {
      expect(parseSlotTime('09:00'), (9, 0));
      expect(parseSlotTime('9:30'), (9, 30));
      expect(parseSlotTime('14:30:00'), (14, 30));
      expect(parseSlotTime('00:15'), (0, 15));
      expect(parseSlotTime('23:59'), (23, 59));
    });

    test('12-hour times, with or without spaces, dots and case', () {
      expect(parseSlotTime('9:00 AM'), (9, 0));
      expect(parseSlotTime('2:30pm'), (14, 30));
      expect(parseSlotTime('9 am'), (9, 0));
      expect(parseSlotTime('12:00 PM'), (12, 0), reason: 'noon');
      expect(parseSlotTime('12:30 AM'), (0, 30), reason: 'just after midnight');
      expect(parseSlotTime('11:59 p.m.'), (23, 59));
    });

    test('things that are not a time are not guessed at', () {
      expect(parseSlotTime(''), isNull);
      expect(parseSlotTime('morning'), isNull);
      expect(parseSlotTime('25:00'), isNull);
      expect(parseSlotTime('10:75'), isNull);
      expect(parseSlotTime('13:00 PM'), isNull);
      expect(parseSlotTime('0 AM'), isNull);
    });
  });

  group('an invite from the server', () {
    Map<String, dynamic> slot(int i, String date, String time, {int type = 3, String? link, String? venue}) =>
        {'index': i, 'date': date, 'time': time, 'interview_type': type, 'type_label': 'Virtual', 'venue': venue, 'meeting_link': link};

    Map<String, dynamic> json(List<Map<String, dynamic>> slots) => {
          'token': 'abc',
          'application_id': 7,
          'job_title': 'Accountant',
          'company_name': 'Acme',
          'company_logo': null,
          'notes': ' Bring your ID ',
          'expires_at': '2026-12-30 17:00:00',
          'slots': slots,
        };

    test('reads its fields', () {
      final invite = InterviewInvite.fromJson(json([slot(0, '2026-12-28', '10:00', link: 'https://meet.example.com/x')]));

      expect(invite.token, 'abc');
      expect(invite.jobTitle, 'Accountant');
      expect(invite.notes, 'Bring your ID');
      expect(invite.expiresAt, DateTime(2026, 12, 30, 17));
      expect(invite.slots.single.day, DateTime(2026, 12, 28));
      expect((invite.slots.single.hour, invite.slots.single.minute), (10, 0));
      expect(invite.slots.single.meetingLink, 'https://meet.example.com/x');
    });

    test('lists the times earliest first, but keeps each one\'s own index for booking', () {
      final invite = InterviewInvite.fromJson(json([
        slot(0, '2026-12-30', '09:00'),
        slot(1, '2026-12-28', '14:00'),
        slot(2, '2026-12-28', '09:30'),
      ]));

      expect(invite.slots.map((s) => s.index), [2, 1, 0]);
    });

    test('a time that cannot be read is still shown as the employer typed it', () {
      final s = InterviewInvite.fromJson(json([slot(0, '2026-12-28', 'after lunch')])).slots.single;

      expect(s.hasTime, isFalse);
      expect(s.rawTime, 'after lunch');
    });

    test('an unreadable date does not break the invite', () {
      final s = InterviewInvite.fromJson(json([slot(0, 'soon', '10:00')])).slots.single;

      expect(s.day, isNull);
    });

    test('one malformed slot does not hide the others', () {
      final invite = InterviewInvite.fromJson(json([
        slot(0, '2026-12-28', '10:00'),
        {'oops': true},
        slot(2, '2026-12-29', '11:00'),
      ]));

      expect(invite.slots.map((s) => s.index), [0, 2]);
    });
  });
}
