import 'package:ajiriwa/features/notifications/domain/entities/app_notification.dart';
import 'package:ajiriwa/features/notifications/presentation/notification_destination.dart';
import 'package:flutter_test/flutter_test.dart';

AppNotification _n({String? url, int? applicationId, int? jobId, String? jobSlug, String? kind}) => AppNotification(
      id: '1',
      title: 'Title',
      message: 'Message',
      kind: kind,
      actionUrl: url,
      applicationId: applicationId,
      jobId: jobId,
      jobSlug: jobSlug,
      read: false,
    );

void main() {
  group('NotificationDestination', () {
    test('an interview invitation opens My Interviews, where attendance is confirmed, not the application', () {
      expect(NotificationDestination.resolve(_n(kind: 'interview_scheduled', applicationId: 9, url: '/my-interviews')), '/interviews');
      expect(NotificationDestination.resolve(_n(kind: 'interview_reminder', applicationId: 9)), '/interviews');
    });

    test('an offer of several times opens My Interviews, from the bell and from the push', () {
      expect(NotificationDestination.resolve(_n(kind: 'interview_self_schedule', applicationId: 9)), '/interviews');
      expect(NotificationDestination.resolve(_n(url: 'https://www.ajiriwa.net/interview/schedule/abc123def')), '/interviews');
    });

    test('the push for it (which carries only a link) goes there too', () {
      expect(NotificationDestination.resolve(_n(url: 'https://www.ajiriwa.net/my-interviews')), '/interviews');
    });

    test('other interview notices, like "did you attend?", still open the application', () {
      expect(NotificationDestination.resolve(_n(kind: 'interview_attendance_check', applicationId: 9)), '/application/9');
    });

    test('an assessment invitation opens the test, not the application it belongs to', () {
      final token = 'a' * 64;
      expect(
        NotificationDestination.resolve(_n(kind: 'assessment_invitation', applicationId: 4741, url: '/assessment/$token')),
        '/assessments/$token',
      );
    });

    test('a full website link to an assessment works too (as a push carries it)', () {
      expect(
        NotificationDestination.resolve(_n(kind: 'assessment_invitation', url: 'https://www.ajiriwa.net/assessment/abc123')),
        '/assessments/abc123',
      );
    });

    test('other notifications about an application still open the application', () {
      expect(NotificationDestination.resolve(_n(kind: 'application_reply', applicationId: 9)), '/application/9');
    });

    test('an application id opens that application, whatever the link says', () {
      expect(
        NotificationDestination.resolve(_n(applicationId: 4741, url: '/my-applications')),
        '/application/4741',
      );
    });

    test('a reminder to finish a draft opens the job and starts applying', () {
      expect(
        NotificationDestination.resolve(_n(applicationId: 9059, url: '/apply/system-developer-voom')),
        '/job/system-developer-voom?apply=1',
      );
    });

    test('a job slug opens the job', () {
      expect(NotificationDestination.resolve(_n(jobSlug: 'accountant-xyz')), '/job/accountant-xyz');
    });

    test('generic links map to the matching tab or screen', () {
      expect(NotificationDestination.resolve(_n(url: '/my-applications')), '/applications');
      expect(NotificationDestination.resolve(_n(url: '/auto-apply?tab=applied&slug=x')), '/auto-apply');
      expect(NotificationDestination.resolve(_n(url: '/browse/jobs')), '/jobs');
      expect(NotificationDestination.resolve(_n(url: 'https://www.ajiriwa.net/view-job/some-job')), '/job/some-job');
    });

    test('no link and no ids means there is nothing to open', () {
      expect(NotificationDestination.resolve(_n()), isNull);
      expect(NotificationDestination.resolve(_n(url: 'https://www.ajiriwa.net/subscription/packages')), isNull);
    });
  });
}
